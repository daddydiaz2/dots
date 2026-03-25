import express from 'express';
import cors from 'cors';
import { createServer } from 'http';

const app = express();
app.use(cors());
app.use(express.json({ limit: '100mb' }));

const OLLAMA_BASE_URL = 'http://s3.infrabit.com.ar:11434/v1';
const MODEL = 'huihui_ai/glm-4.7-flash-abliterated:latest';

app.post('/v1/messages', async (req, res) => {
  try {
    const { messages, system, max_tokens, stream } = req.body;
    
    const ollamaMessages = [
      ...(system ? [{ role: 'system', content: system }] : []),
      ...messages.map(m => ({
        role: m.role === 'user' ? 'user' : 'assistant',
        content: typeof m.content === 'string' ? m.content : m.content?.map(c => c.text || c.content || '').join('')
      }))
    ];

    if (stream) {
      res.setHeader('Content-Type', 'text/event-stream');
      res.setHeader('Cache-Control', 'no-cache');
      res.setHeader('Connection', 'keep-alive');
      res.flushHeaders();

      const response = await fetch(`${OLLAMA_BASE_URL}/chat/completions`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          model: MODEL,
          messages: ollamaMessages,
          max_tokens: max_tokens || 4096,
          stream: true
        })
      });

      const reader = response.body.getReader();
      const decoder = new TextDecoder();
      let buffer = '';

      while (true) {
        const { done, value } = await reader.read();
        if (done) break;

        buffer += decoder.decode(value, { stream: true });
        const lines = buffer.split('\n');
        buffer = lines.pop() || '';

        for (const line of lines) {
          if (line.startsWith('data: ')) {
            const data = line.slice(6);
            if (data === '[DONE]') {
              res.write('data: [DONE]\n\n');
            } else {
              try {
                const parsed = JSON.parse(data);
                const content = parsed.choices?.[0]?.delta?.content || '';
                const reasoning = parsed.choices?.[0]?.delta?.reasoning || '';
                const text = content + (reasoning ? '\n\n[Reasoning]\n' + reasoning : '');
                
                if (text) {
                  res.write(`data: ${JSON.stringify({
                    type: 'content_block_delta',
                    index: 0,
                    delta: { type: 'text_delta', text }
                  })}\n\n`);
                }
              } catch (e) {}
            }
          }
        }
      }
      
      res.write('data: [DONE]\n\n');
      res.end();
    } else {
      const response = await fetch(`${OLLAMA_BASE_URL}/chat/completions`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          model: MODEL,
          messages: ollamaMessages,
          max_tokens: max_tokens || 4096,
          stream: false
        })
      });

      const data = await response.json();
      const choices = data.choices || [];
      const msg = choices[0]?.message || {};
      const content = msg.content || '';
      const reasoning = msg.reasoning || '';
      const fullText = content + (reasoning ? '\n\n[Reasoning]\n' + reasoning : '');

      res.json({
        id: 'msg_' + Date.now(),
        type: 'message',
        role: 'assistant',
        content: [{ type: 'text', text: fullText }],
        model: MODEL,
        stop_reason: choices[0]?.finish_reason || 'end_turn',
        stop_sequence: null,
        usage: {
          input_tokens: data.usage?.prompt_tokens || 0,
          output_tokens: data.usage?.completion_tokens || 0
        }
      });
    }
  } catch (error) {
    console.error('Proxy error:', error);
    res.status(500).json({ error: error.message });
  }
});

const PORT = 8080;
createServer(app).listen(PORT, () => {
  console.log(`Claude-to-Ollama proxy running on http://localhost:${PORT}`);
  console.log(`Model: ${MODEL}`);
});

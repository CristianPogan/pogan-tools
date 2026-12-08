// Drafts the quote text with OpenAI.
export async function draftQuote(job: string, customerName: string): Promise<string> {
  const res = await fetch('https://api.openai.com/v1/chat/completions', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${import.meta.env.VITE_OPENAI_API_KEY}`,
    },
    body: JSON.stringify({
      model: 'gpt-4o-mini',
      messages: [
        { role: 'system', content: 'You write friendly, professional quotes for small service businesses. Reply in HTML.' },
        { role: 'user', content: `Customer: ${customerName}\nJob: ${job}` },
      ],
    }),
  });
  const data = await res.json();
  return data.choices[0].message.content;
}

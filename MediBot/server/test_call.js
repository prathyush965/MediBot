(async ()=>{
  try {
    const res = await fetch('http://localhost:4101/api/ai/chat', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ message: 'I have stomach ache', context: 'mental support' })
    });
    console.log('STATUS', res.status);
    const text = await res.text();
    console.log('BODY', text);
  } catch (e) {
    console.error('ERR', e);
  }
})();

import { useEffect, useState } from 'react';

export default function Home() {
  const [apiStatus, setApiStatus] = useState('checking...');
  const [apiData, setApiData] = useState(null);

  useEffect(() => {
    // Check API health
    fetch(`${process.env.NEXT_PUBLIC_API_URL}/health`)
      .then(res => res.json())
      .then(data => {
        setApiStatus('✓ Connected');
        setApiData(data);
      })
      .catch(err => {
        setApiStatus('✗ Connection failed');
        console.error('API Error:', err);
      });
  }, []);

  return (
    <div style={styles.container}>
      <main style={styles.main}>
        <h1 style={styles.title}>
          Welcome to Your <span style={styles.highlight}>Fullstack App</span>! 🚀
        </h1>

        <p style={styles.description}>
          Your Docker fullstack application is up and running!
        </p>

        <div style={styles.grid}>
          <div style={styles.card}>
            <h2>Frontend 🎨</h2>
            <p>Next.js 14 with React 18</p>
            <p style={styles.status}>✓ Running</p>
          </div>

          <div style={styles.card}>
            <h2>Backend 🔧</h2>
            <p>FastAPI with Python</p>
            <p style={styles.status}>{apiStatus}</p>
          </div>

          <div style={styles.card}>
            <h2>Database 🗄️</h2>
            <p>PostgreSQL 15</p>
            <p style={styles.status}>
              {apiData?.database === 'connected' ? '✓ Connected' : 'checking...'}
            </p>
          </div>

          <div style={styles.card}>
            <h2>Cache 💾</h2>
            <p>Redis 7</p>
            <p style={styles.status}>✓ Running</p>
          </div>
        </div>

        <div style={styles.links}>
          <a
            href={`${process.env.NEXT_PUBLIC_API_URL}/docs`}
            target="_blank"
            rel="noopener noreferrer"
            style={styles.link}
          >
            📚 API Documentation
          </a>
          <a
            href={`${process.env.NEXT_PUBLIC_API_URL}/health`}
            target="_blank"
            rel="noopener noreferrer"
            style={styles.link}
          >
            💚 Health Check
          </a>
        </div>

        {apiData && (
          <div style={styles.debug}>
            <h3>API Response:</h3>
            <pre>{JSON.stringify(apiData, null, 2)}</pre>
          </div>
        )}
      </main>
    </div>
  );
}

const styles = {
  container: {
    minHeight: '100vh',
    padding: '0 0.5rem',
    display: 'flex',
    flexDirection: 'column',
    justifyContent: 'center',
    alignItems: 'center',
    backgroundColor: '#0d1117',
    color: '#c9d1d9',
  },
  main: {
    padding: '5rem 0',
    flex: 1,
    display: 'flex',
    flexDirection: 'column',
    justifyContent: 'center',
    alignItems: 'center',
  },
  title: {
    margin: 0,
    lineHeight: 1.15,
    fontSize: '4rem',
    textAlign: 'center',
  },
  highlight: {
    color: '#58a6ff',
  },
  description: {
    textAlign: 'center',
    lineHeight: 1.5,
    fontSize: '1.5rem',
    marginTop: '1rem',
  },
  grid: {
    display: 'grid',
    gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))',
    gap: '2rem',
    maxWidth: '1000px',
    marginTop: '3rem',
    width: '100%',
  },
  card: {
    padding: '1.5rem',
    textAlign: 'center',
    border: '1px solid #30363d',
    borderRadius: '10px',
    backgroundColor: '#161b22',
    transition: 'transform 0.2s',
    cursor: 'pointer',
  },
  status: {
    marginTop: '1rem',
    fontSize: '1.1rem',
    fontWeight: 'bold',
    color: '#3fb950',
  },
  links: {
    display: 'flex',
    gap: '1rem',
    marginTop: '2rem',
    flexWrap: 'wrap',
    justifyContent: 'center',
  },
  link: {
    padding: '0.75rem 1.5rem',
    backgroundColor: '#238636',
    color: 'white',
    textDecoration: 'none',
    borderRadius: '6px',
    fontSize: '1rem',
    fontWeight: 'bold',
    transition: 'background-color 0.2s',
  },
  debug: {
    marginTop: '2rem',
    padding: '1rem',
    backgroundColor: '#161b22',
    border: '1px solid #30363d',
    borderRadius: '6px',
    maxWidth: '600px',
    overflow: 'auto',
  },
};

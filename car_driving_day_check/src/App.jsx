import { useState } from 'react';
import Header from './components/Header';
import CarForm from './components/CarForm';
import ResultCard from './components/ResultCard';
import Calendar from './components/Calendar';
import './App.css';

function App() {
  const [result, setResult] = useState(null);
  // result: { carCode, numericPart, canDrive }

  const today = new Date();
  const dayNum = today.getDate();

  const handleCheck = (carCode, numericPart) => {
    const dayEven = dayNum % 2 === 0;
    const carEven = numericPart % 2 === 0;
    const canDrive = dayEven === carEven;

    setResult({ carCode, numericPart, canDrive });
  };

  return (
    <div className="app">
      <Header />

      <main className="app-content">
        <div className="app-left">
          <CarForm onCheck={handleCheck} />
          {result && (
            <ResultCard
              key={result.carCode + result.numericPart}
              carCode={result.carCode}
              numericPart={result.numericPart}
              canDrive={result.canDrive}
            />
          )}
        </div>

        <div className="app-right">
          <Calendar checkedNumber={result ? result.numericPart : null} />
        </div>
      </main>

      <footer className="app-footer">
        <p>
          <span className="footer-emoji">🚦</span>
          <strong>Rule:</strong> On <em>even</em> days → cars starting with <em>even</em> numbers can drive.
          On <em>odd</em> days → cars starting with <em>odd</em> numbers can drive.
        </p>
      </footer>
    </div>
  );
}

export default App;

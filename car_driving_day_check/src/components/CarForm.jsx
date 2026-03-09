import { useState } from 'react';
import './CarForm.css';

export default function CarForm({ onCheck }) {
    const [carCode, setCarCode] = useState('');
    const [shake, setShake] = useState(false);
    const [error, setError] = useState('');

    const handleSubmit = (e) => {
        e.preventDefault();
        const trimmed = carCode.trim();

        if (!trimmed) {
            triggerError('Please enter a car number!');
            return;
        }

        // Extract leading digits
        const match = trimmed.match(/^(\d+)/);
        if (!match) {
            triggerError('Car number must start with a digit (e.g., 2A, 38W)');
            return;
        }

        const numericPart = parseInt(match[1], 10);
        setError('');
        onCheck(trimmed.toUpperCase(), numericPart);
    };

    const triggerError = (msg) => {
        setError(msg);
        setShake(true);
        setTimeout(() => setShake(false), 500);
    };

    return (
        <div className={`car-form-wrapper glass-card ${shake ? 'shake' : ''}`}>
            <div className="form-header">
                <span className="form-icon">🔍</span>
                <h2 className="form-title">Enter Your Car Number</h2>
            </div>
            <p className="form-subtitle">
                Type the starting characters of your license plate
            </p>

            <form onSubmit={handleSubmit} className="car-form" id="car-check-form">
                <div className="input-group">
                    <input
                        type="text"
                        id="car-number-input"
                        className={`car-input ${error ? 'input-error' : ''}`}
                        placeholder="e.g. 2A, 1T, 38W"
                        value={carCode}
                        onChange={(e) => {
                            setCarCode(e.target.value.toUpperCase());
                            if (error) setError('');
                        }}
                        autoComplete="off"
                        maxLength={10}
                    />
                    <button type="submit" className="check-btn" id="check-button">
                        <span className="btn-text">Check Now!</span>
                        <span className="btn-icon">🚗</span>
                    </button>
                </div>
                {error && (
                    <p className="error-message" role="alert">
                        <span>⚠️</span> {error}
                    </p>
                )}
            </form>

            <div className="form-examples">
                <span className="examples-label">Try:</span>
                {['2A', '7K', '38W', '11T'].map((ex) => (
                    <button
                        key={ex}
                        className="example-chip"
                        onClick={() => {
                            setCarCode(ex);
                            setError('');
                        }}
                        type="button"
                    >
                        {ex}
                    </button>
                ))}
            </div>
        </div>
    );
}

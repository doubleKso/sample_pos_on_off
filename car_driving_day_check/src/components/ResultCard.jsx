import './ResultCard.css';

export default function ResultCard({ carCode, numericPart, canDrive }) {
    const today = new Date();
    const dayNum = today.getDate();
    const dayParity = dayNum % 2 === 0 ? 'Even' : 'Odd';
    const carParity = numericPart % 2 === 0 ? 'Even' : 'Odd';

    return (
        <div className={`result-card glass-card ${canDrive ? 'result-pass' : 'result-fail'}`}>
            <div className="result-emoji-row">
                <span className="result-emoji" role="img" aria-label={canDrive ? 'check' : 'cross'}>
                    {canDrive ? '🎉' : '😢'}
                </span>
            </div>

            <h3 className="result-title">
                {canDrive ? 'Yes! You Can Drive Today!' : 'Sorry, Not Today!'}
            </h3>

            <p className="result-subtitle">
                {canDrive
                    ? 'Your car is allowed on the road. Drive safe! 🛣️'
                    : 'Your car is restricted today. Try again tomorrow! 🚌'}
            </p>

            <div className="result-breakdown">
                <div className="breakdown-item">
                    <span className="breakdown-label">Car Number</span>
                    <span className="breakdown-value">{carCode}</span>
                    <span className={`breakdown-chip ${carParity.toLowerCase()}`}>{carParity}</span>
                </div>
                <div className="breakdown-divider">
                    <span>{canDrive ? '=' : '≠'}</span>
                </div>
                <div className="breakdown-item">
                    <span className="breakdown-label">Today's Date</span>
                    <span className="breakdown-value">{dayNum}{getOrdinal(dayNum)}</span>
                    <span className={`breakdown-chip ${dayParity.toLowerCase()}`}>{dayParity}</span>
                </div>
            </div>

            <div className={`result-verdict ${canDrive ? 'verdict-pass' : 'verdict-fail'}`}>
                <span className="verdict-icon">{canDrive ? '✅' : '❌'}</span>
                <span className="verdict-text">
                    {carParity} car + {dayParity} day = {canDrive ? 'MATCH!' : 'NO MATCH'}
                </span>
            </div>
        </div>
    );
}

function getOrdinal(n) {
    const s = ['th', 'st', 'nd', 'rd'];
    const v = n % 100;
    return s[(v - 20) % 10] || s[v] || s[0];
}

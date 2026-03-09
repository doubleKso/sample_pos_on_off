import './Header.css';

export default function Header() {
    const today = new Date();
    const dayOfWeek = today.toLocaleDateString('en-US', { weekday: 'long' });
    const dateStr = today.toLocaleDateString('en-US', {
        year: 'numeric',
        month: 'long',
        day: 'numeric',
    });
    const dayNum = today.getDate();
    const isEven = dayNum % 2 === 0;

    return (
        <header className="header">
            <div className="header-content">
                <div className="header-title-row">
                    <span className="header-car emoji-float" role="img" aria-label="car">🚗</span>
                    <h1 className="header-title">
                        Can I Drive <span className="header-highlight">Today?</span>
                    </h1>
                    <span className="header-car emoji-float" role="img" aria-label="car" style={{ animationDelay: '1.5s' }}>🏎️</span>
                </div>
                <p className="header-tagline">Check if your car is allowed on the road today!</p>
                <div className="header-date-badge glass-card">
                    <span className="header-calendar-icon">📅</span>
                    <div className="header-date-info">
                        <span className="header-day-name">{dayOfWeek}</span>
                        <span className="header-date-text">{dateStr}</span>
                    </div>
                    <span className={`header-parity-chip ${isEven ? 'even' : 'odd'}`}>
                        {isEven ? 'Even Day' : 'Odd Day'}
                    </span>
                </div>
            </div>
        </header>
    );
}

import { useState } from 'react';
import './Calendar.css';

const WEEKDAYS = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
const MONTH_NAMES = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
];

export default function Calendar({ checkedNumber }) {
    const today = new Date();
    const [viewYear, setViewYear] = useState(today.getFullYear());
    const [viewMonth, setViewMonth] = useState(today.getMonth());

    const isCurrentMonth = viewYear === today.getFullYear() && viewMonth === today.getMonth();
    const todayDate = today.getDate();

    // Days in month
    const daysInMonth = new Date(viewYear, viewMonth + 1, 0).getDate();
    // First day of week (0 = Sun)
    const firstDayOfWeek = new Date(viewYear, viewMonth, 1).getDay();

    // Build grid
    const cells = [];
    for (let i = 0; i < firstDayOfWeek; i++) {
        cells.push(null); // empty
    }
    for (let d = 1; d <= daysInMonth; d++) {
        cells.push(d);
    }

    const goToPrevMonth = () => {
        if (viewMonth === 0) {
            setViewMonth(11);
            setViewYear(viewYear - 1);
        } else {
            setViewMonth(viewMonth - 1);
        }
    };

    const goToNextMonth = () => {
        if (viewMonth === 11) {
            setViewMonth(0);
            setViewYear(viewYear + 1);
        } else {
            setViewMonth(viewMonth + 1);
        }
    };

    const goToToday = () => {
        setViewYear(today.getFullYear());
        setViewMonth(today.getMonth());
    };

    const getDayClass = (day) => {
        if (day === null) return 'cal-cell cal-empty';

        const classes = ['cal-cell'];
        const isToday = isCurrentMonth && day === todayDate;

        if (checkedNumber !== null) {
            const dayEven = day % 2 === 0;
            const carEven = checkedNumber % 2 === 0;
            if (dayEven === carEven) {
                classes.push('cal-allowed');
            } else {
                classes.push('cal-restricted');
            }
        } else {
            classes.push('cal-neutral');
        }

        if (isToday) {
            classes.push('cal-today');
        }

        return classes.join(' ');
    };

    return (
        <div className="calendar-wrapper glass-card">
            <div className="cal-header">
                <button className="cal-nav-btn" onClick={goToPrevMonth} aria-label="Previous month" id="cal-prev">
                    ←
                </button>
                <div className="cal-month-year" onClick={goToToday} title="Go to current month">
                    <span className="cal-month-icon">📅</span>
                    <span className="cal-month-name">{MONTH_NAMES[viewMonth]}</span>
                    <span className="cal-year">{viewYear}</span>
                </div>
                <button className="cal-nav-btn" onClick={goToNextMonth} aria-label="Next month" id="cal-next">
                    →
                </button>
            </div>

            <div className="cal-grid">
                {WEEKDAYS.map((d) => (
                    <div key={d} className="cal-weekday">{d}</div>
                ))}
                {cells.map((day, i) => (
                    <div key={i} className={getDayClass(day)}>
                        {day !== null && (
                            <>
                                <span className="cal-day-num">{day}</span>
                                {checkedNumber !== null && (
                                    <span className="cal-day-icon">
                                        {(day % 2 === 0) === (checkedNumber % 2 === 0) ? '✓' : '✕'}
                                    </span>
                                )}
                            </>
                        )}
                    </div>
                ))}
            </div>

            <div className="cal-legend">
                {checkedNumber !== null ? (
                    <>
                        <div className="legend-item">
                            <span className="legend-dot legend-allowed"></span>
                            <span>Can Drive</span>
                        </div>
                        <div className="legend-item">
                            <span className="legend-dot legend-restricted"></span>
                            <span>Restricted</span>
                        </div>
                    </>
                ) : (
                    <div className="legend-item legend-hint">
                        <span>💡</span>
                        <span>Check a car number to see driving days</span>
                    </div>
                )}
                <div className="legend-item">
                    <span className="legend-dot legend-today"></span>
                    <span>Today</span>
                </div>
            </div>
        </div>
    );
}

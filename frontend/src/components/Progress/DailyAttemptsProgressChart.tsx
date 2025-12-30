import React, { useEffect, useState } from 'react';
import { AnalysisService } from '../../services/analysis';
import {
  BarChart,
  Bar,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  Legend,
  ResponsiveContainer,
} from 'recharts';

interface Attempt {
  score: number;
  shotType: string;
  createdAt: string;
}

interface Props {
  date: string; // Format: 'YYYY-MM-DD'
}


const DailyAttemptsProgressChart: React.FC<Props> = ({ date }) => {
  const [attempts, setAttempts] = useState<Attempt[]>([]);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    setLoading(true);
    console.log('[DailyAttemptsProgressChart] date prop:', date);
    AnalysisService.getAnalysisHistory({ page: 1, limit: 1000, total: 0 }, undefined, {
      dateRange: [date, date]
    })
      .then((result) => {
        console.log('[DailyAttemptsProgressChart] backend response:', result);
        const filtered = result.analyses.filter((a: any) => {
          const attemptDate = (a.created_at || a.createdAt || '').slice(0, 10);
          return attemptDate === date;
        });
        console.log('[DailyAttemptsProgressChart] filtered attempts:', filtered);
        const mapped = filtered.map((a: any) => ({
          score: a.score,
          shotType: a.shotType,
          createdAt: a.created_at || a.createdAt
        }));
        setAttempts(mapped);
      })
      .finally(() => setLoading(false));
  }, [date]);

  // Prepare data for Recharts
  const chartData = attempts.map((a) => ({
    time: new Date(a.createdAt).toLocaleTimeString(),
    score: a.score,
    shotType: a.shotType,
  }));
  console.log('[DailyAttemptsProgressChart] chartData:', chartData);

  return (
    <div className="bg-white p-4 rounded shadow">
      <h3 className="text-lg font-bold mb-2">Attempts Progress for {date}</h3>
      {loading ? (
        <div>Loading...</div>
      ) : attempts.length === 0 ? (
        <div>No attempts found for this day.</div>
      ) : (
        <div style={{ width: '100%', height: 300 }}>
          <ResponsiveContainer width="100%" height={300}>
            <BarChart data={chartData} margin={{ top: 20, right: 30, left: 0, bottom: 5 }}>
              <CartesianGrid strokeDasharray="3 3" />
              <XAxis dataKey="time" angle={-45} textAnchor="end" height={60} />
              <YAxis domain={[0, 100]} />
              <Tooltip />
              <Legend />
              <Bar dataKey="score" fill="#06B6D4" />
            </BarChart>
          </ResponsiveContainer>
        </div>
      )}
    </div>
  );
};

export default DailyAttemptsProgressChart;

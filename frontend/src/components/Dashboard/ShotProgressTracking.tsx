import { useEffect, useState } from 'react';
import { DashboardService } from '../../services/dashboard';
// If using Chart.js, install react-chartjs-2 and chart.js
// import { Bar } from 'react-chartjs-2';

interface ProgressEntry {
  date: string;
  shotName: string;
  progressPercent: number;
  note?: string;
}

function ShotProgressTracking() {
  const [progressData, setProgressData] = useState<ProgressEntry[]>([]);

  useEffect(() => {
    // Fetch all progress data (not just today)
    DashboardService.getProgressData('1y', ['overall', 'balance', 'timing', 'posture', 'footwork'])
      .then((data: any) => {
        console.log('ShotProgressTracking API response:', data);
        let entries: ProgressEntry[] = [];
        if (Array.isArray(data)) {
          entries = data;
        } else if (data.entries && Array.isArray(data.entries)) {
          entries = data.entries;
        } else if (data.metrics && Array.isArray(data.metrics)) {
          entries = data.metrics;
        } else if (data.data && Array.isArray(data.data)) {
          entries = data.data;
        } else {
          // Fallback: try to find an array in the object
          const arr = Object.values(data).find(v => Array.isArray(v));
          entries = arr || [];
        }
        console.log('ShotProgressTracking parsed entries:', entries);
        setProgressData(entries);
      });
  }, []);

  useEffect(() => {
    console.log('ShotProgressTracking progressData state:', progressData);
  }, [progressData]);
  // Prepare chart data (if using Chart.js)
  // const chartData = {
  //   labels: progressData.map(entry => entry.date),
  //   datasets: [
  //     {
  //       label: 'Progress %',
  //       data: progressData.map(entry => entry.progressPercent),
  //       backgroundColor: 'rgba(54, 162, 235, 0.6)',
  //     },
  //   ],
  // };

  return (
    <div>
      <h2 className="text-xl font-bold mb-4">Shot Progress Tracking</h2>
      {/* Uncomment below to use Chart.js */}
      {/* <Bar data={chartData} /> */}
      <table className="min-w-full border text-sm">
        <thead>
          <tr className="bg-gray-100">
            <th className="border px-2 py-1">Date</th>
            <th className="border px-2 py-1">Shot</th>
            <th className="border px-2 py-1">Progress %</th>
            <th className="border px-2 py-1">Notes</th>
          </tr>
        </thead>
        <tbody>
          {progressData.map((entry, idx) => (
            <tr key={idx}>
              <td className="border px-2 py-1">{entry.date}</td>
              <td className="border px-2 py-1">{entry.shotName}</td>
              <td className="border px-2 py-1">{entry.progressPercent}</td>
              <td className="border px-2 py-1">{entry.note || '-'}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

export default ShotProgressTracking;

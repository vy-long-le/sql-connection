import { Chart } from "chart.js/auto";
import { domMap } from "../sentiment.dom";
import {
  fetchProductAverageSentiment,
  fetchProductAverageSentimentWorst,
} from "../api/sentiment.api";

export async function bestWorstChart() {
  const canvasEl = domMap["chart-best-worst"];
  const statusEl = domMap["best-worst-status"];

  try {
    let chart = Chart.getChart(canvasEl);
    if (chart) chart.destroy();

    const [bests, worsts] = await Promise.all([
      fetchProductAverageSentiment(),
      fetchProductAverageSentimentWorst(),
    ]);
    worsts.reverse();
    const names: string[] = [
      ...bests.map((b) => b.ten_sp ?? "Unknown"),
      ...worsts.map((w) => w.ten_sp ?? "Unknown"),
    ];
    const values: number[] = [
      ...bests.map((b) => b.avg_sentiment),
      ...worsts.map((w) => w.avg_sentiment),
    ];

    chart = new Chart(canvasEl, {
      type: "bar",
      data: {
        labels: names,
        datasets: [
          {
            label: "Trung Bình",
            data: values,
            backgroundColor: values.map((v) =>
              v >= 0 ? "#2e7d32" : "#b3261e",
            ),
          },
        ],
      },
      options: {
        indexAxis: "y",
        maintainAspectRatio: false,
        plugins: {
          legend: { display: false },
        },
        scales: {
          x: {
            min: -1,
            max: 1,
          },
        },
      },
    });

    statusEl.hidden = true;
  } catch (error) {
    statusEl.hidden = false;
    statusEl.textContent = "could not load";
    statusEl.classList.add("error");
    console.error(error);
  }
}

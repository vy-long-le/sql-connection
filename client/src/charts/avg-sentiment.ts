import { Chart } from "chart.js/auto";
import { domMap } from "../sentiment.dom";
import { fetchProductAverageSentiment } from "../api/sentiment.api";

export async function productAverageSentimentChart() {
  const canvasEl = domMap["chart-top-sentiment"];
  const statusEl = domMap["top-sentiment-status"];

  try {
    let chart = Chart.getChart(canvasEl);
    if (chart) chart.destroy();

    const rows = await fetchProductAverageSentiment();
    const names: string[] = rows.map((r) => r.ten_sp ?? "Unknown");
    const values: number[] = rows.map((r) => r.avg_sentiment ?? 0);

    chart = new Chart(canvasEl, {
      type: "bar",
      data: {
        labels: names,
        datasets: [
          {
            label: "Trung Bình",
            data: values,
            backgroundColor: "#ffd400",
            borderColor: "#141414",
            borderWidth: 2,
          },
        ],
      },
      options: {
        indexAxis: "y",
        maintainAspectRatio: false,
        plugins: { legend: { display: false } },
        scales: {
          x: {
            beginAtZero: true,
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

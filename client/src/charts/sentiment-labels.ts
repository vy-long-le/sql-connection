import { Chart } from "chart.js/auto";
import { domMap } from "../sentiment.dom";
import { fetchSentimentLabels } from "../api/sentiment.api";
import type {
  SentimentLabelData,
  SentimentLabel,
} from "../types/sentiment.types";

const colors: Record<SentimentLabel, string> = {
  Positive: "#2e7d32",
  Neutral: "#dcdcd4",
  Negative: "#b3261e",
};

export async function sentimentLabelsChart() {
  const canvasEl = domMap["chart-sentiment-labels"];
  const statusEl = domMap["sentiment-labels-status"];

  try {
    let chart = Chart.getChart(canvasEl);
    if (chart) chart.destroy();

    const rows = await fetchSentimentLabels();
    const names: SentimentLabel[] = rows.map((row) => row.sentiment_label);
    const values: number[] = rows.map((row) => row.comments);

    chart = new Chart(canvasEl, {
      type: "doughnut",
      data: {
        labels: names,
        datasets: [
          {
            label: "Bình Luận",
            data: values,
            backgroundColor: names.map((name) => colors[name]),
            borderColor: "#141414",
            borderWidth: 2,
            hoverOffset: 8,
          },
        ],
      },
      options: {
        maintainAspectRatio: false,
        cutout: "60%",
        plugins: {
          legend: { position: "bottom" },
          tooltip: {
            callbacks: {
              label: (context) => {
                const total = values.reduce((sum, n) => sum + n, 0);
                const percent = ((context.parsed / total) * 100).toFixed(1);
                return `${context.parsed} bình luận (${percent}%)`;
              },
            },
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

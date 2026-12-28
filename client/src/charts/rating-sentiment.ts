import { Chart } from "chart.js/auto";
import { domMap } from "../sentiment.dom";
import { fetchProductRatingSentiment } from "../api/sentiment.api";

interface SentimentPoint {
  x: number;
  y: number;
  name: string | null;
}

export async function productRatingSentimentChart() {
  const canvasEl = domMap["chart-rating-sentiment"];
  const statusEl = domMap["rating-sentiment-status"];

  try {
    let chart = Chart.getChart(canvasEl);
    if (chart) chart.destroy();

    const rows = await fetchProductRatingSentiment();
    const validRows = rows.filter(
      (r) =>
        r.ten_sp !== null &&
        r.rating_score !== null &&
        r.sentiment_score !== null,
    );
    const points: SentimentPoint[] = validRows.map((r) => ({
      x: r.rating_score as number,
      y: r.sentiment_score as number,
      name: r.ten_sp as string,
    }));

    chart = new Chart<"scatter", SentimentPoint[]>(canvasEl, {
      type: "scatter",
      data: {
        datasets: [
          {
            label: "Trung Bình",
            data: points,
          },
        ],
      },
      options: {
        maintainAspectRatio: false,
        plugins: {
          legend: { display: false },
          tooltip: {
            callbacks: {
              label: (context) =>
                `${(context.raw as { name: string }).name}: ${context.parsed.x}, ${context.parsed.y}`,
            },
          },
        },
        scales: {
          x: {
            title: { display: true, text: "Rating" },
            min: 0,
            max: 5,
          },
          y: {
            title: { display: true, text: "Sentiment" },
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

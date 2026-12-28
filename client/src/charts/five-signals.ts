import { Chart } from "chart.js/auto";
import { domMap } from "../sentiment.dom";
import { fetchRecommendationScore } from "../api/sentiment.api";

export async function fiveSignalsRadarChart() {
  const canvasEl = domMap["chart-radar"];
  const statusEl = domMap["radar-status"];

  try {
    let chart = Chart.getChart(canvasEl);
    if (chart) chart.destroy();

    const rows = await fetchRecommendationScore();
    const validRows = rows.filter(
      (r) =>
        r.ten_sp !== null &&
        r.avg_rating !== null &&
        r.avg_sentiment !== null &&
        r.total_like !== null &&
        r.total_share !== null &&
        r.total_view !== null,
    );
    const labels: string[] = [
      "Rating",
      "Sentiment",
      "Likes",
      "Shares",
      "Views",
    ];
    const firstThreeRows = validRows.slice(0, 3);
    const maxLike: number = Math.max(
      ...validRows.map((r) => r.total_like as number),
    );
    const maxShare: number = Math.max(
      ...validRows.map((r) => r.total_share as number),
    );
    const maxView: number = Math.max(
      ...validRows.map((r) => r.total_view as number),
    );
    const names: string[] = firstThreeRows.map((r) => r.ten_sp as string);
    const values: number[][] = firstThreeRows.map((r) => [
      (r.avg_rating as number) / 5,
      ((r.avg_sentiment as number) + 1) / 2,
      (r.total_like as number) / maxLike,
      (r.total_share as number) / maxShare,
      (r.total_view as number) / maxView,
    ]);

    chart = new Chart(canvasEl, {
      type: "radar",
      data: {
        labels,
        datasets: values.map((v, index) => ({
          label: names[index] ?? "",
          data: v,
        })),
      },
      options: {
        maintainAspectRatio: false,
        plugins: {
          legend: { position: "bottom" },
        },
        scales: {
          r: {
            min: 0,
            max: 1,
            ticks: { stepSize: 0.25 },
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

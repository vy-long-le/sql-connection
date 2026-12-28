import { Chart } from "chart.js/auto";
import { domMap } from "../sentiment.dom";
import { fetchRecommendationScore } from "../api/sentiment.api";

interface Point {
  x: number;
  y: number;
  r: number;
  name: string;
  score: number;
}

export async function recommendationScoreChart() {
  const canvasEl = domMap["chart-bubble"];
  const statusEl = domMap["bubble-status"];

  try {
    let chart = Chart.getChart(canvasEl);
    if (chart) chart.destroy();

    const rows = await fetchRecommendationScore();
    const validRows = rows.filter(
      (r) =>
        r.ten_sp !== null &&
        r.total_like !== null &&
        r.total_share !== null &&
        r.total_view !== null &&
        r.recommendation_score !== null,
    );
    const maxView: number = Math.max(
      ...validRows.map((r) => r.total_view as number),
    );
    const point: Point[] = validRows.map((r) => ({
      x: r.total_like as number,
      y: r.total_share as number,
      r: 6 + 18 * Math.sqrt((r.total_view as number) / maxView),
      name: r.ten_sp as string,
      score: r.recommendation_score as number,
    }));

    chart = new Chart(canvasEl, {
      type: "bubble",
      data: {
        datasets: [
          {
            label: "Điểm",
            data: point,
            backgroundColor: "rgba(255, 212, 0, 0.6)",
            borderColor: "#141414",
            borderWidth: 2,
          },
        ],
      },
      options: {
        maintainAspectRatio: false,
        plugins: {
          tooltip: {
            callbacks: {
              label: (context) => {
                const point = context.raw as {
                  name: string;
                  score: number;
                };
                return `${point.name}: ${point.score} điểm`;
              },
            },
          },
        },
        scales: {
          x: {
            grace: "15%",
            title: {
              display: true,
              text: "Lượt Thích",
            },
          },
          y: {
            grace: "15%",
            title: {
              display: true,
              text: "Lượt Chia Sẻ",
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

import { Chart } from "chart.js/auto";
import { domMap } from "../sentiment.dom";
import { fetchProductPositiveNegativeComment } from "../api/sentiment.api";

export async function productPositiveNegativeCommentChart() {
  const canvasEl = domMap["chart-comment-split"];
  const statusEl = domMap["comment-split-status"];

  try {
    let chart = Chart.getChart(canvasEl);
    if (chart) chart.destroy();

    const rows = await fetchProductPositiveNegativeComment();
    const validRows = rows.filter(
      (r) =>
        r.ten_sp !== null &&
        r.positive_comment !== null &&
        r.negative_comment !== null,
    );
    const names: (string | null)[] = validRows.map((r) => r.ten_sp as string);
    const positive: (number | null)[] = validRows.map(
      (r) => r.positive_comment as number,
    );
    const negative: (number | null)[] = validRows.map(
      (r) => r.negative_comment as number,
    );

    chart = new Chart(canvasEl, {
      type: "bar",
      data: {
        labels: names,
        datasets: [
          {
            label: "Bình Luận Tích Cực",
            data: positive,
            backgroundColor: "#2e7d32",
          },
          {
            label: "Bình Luận Tiêu Cực",
            data: negative,
            backgroundColor: "#b3261e",
          },
        ],
      },
      options: {
        maintainAspectRatio: false,
        interaction: {
          mode: "index",
          intersect: false,
        },
        plugins: {
          legend: {
            position: "bottom",
          },
        },
        scales: {
          x: {
            stacked: true,
          },
          y: {
            stacked: true,
            beginAtZero: true,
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

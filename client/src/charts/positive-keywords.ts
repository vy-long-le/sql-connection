import { Chart } from "chart.js/auto";
import { domMap } from "../sentiment.dom";
import { fetchPositiveKeywords } from "../api/sentiment.api";
import { PositiveKeywordData } from "../types/sentiment.types";

const praiseColors = [
  "#257de0", // blue
  "#f47230", // orange
  "#00b894", // aqua
  "#f2a600", // yellow
  "#ee7fac", // pink
  "#008a17", // green
  "#6a4ce2", // violet
];

export async function positiveKeywordsChart() {
  const canvasEl = domMap["chart-praise-words"];
  const statusEl = domMap["praise-words-status"];

  try {
    let chart = Chart.getChart(canvasEl);
    if (chart) chart.destroy();

    const rows: PositiveKeywordData[] = await fetchPositiveKeywords();
    const names: string[] = rows.map((r) => r.extracted_keyword);
    const values: number[] = rows.map((r) => r.frequency);

    chart = new Chart(canvasEl, {
      type: "polarArea",
      data: {
        labels: names,
        datasets: [
          {
            label: "Tần Xuất",
            data: values,
            backgroundColor: praiseColors,
            borderColor: "#141414",
            borderWidth: 2,
          },
        ],
      },
      options: {
        maintainAspectRatio: false,
        plugins: {
          legend: { position: "bottom" },
        },
        scales: {
          r: {
            beginAtZero: true,
            ticks: { display: false },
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

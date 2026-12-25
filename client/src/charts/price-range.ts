import { Chart } from "chart.js/auto";
import { domMap } from "../dom";

export function priceRangeChart() {
  const canvas = domMap["chart-best-sellers"];

  const statusEl = domMap["best-status"];

  if (Chart.getChart(canvas)) Chart.getChart(canvas)?.destroy();

  const names: string[] = [
    "Below 5 mil",
    "From 5 to 15 mil",
    "Above 15 mil",
    "Above 50 mil",
  ];
  const counts: number[] = [5, 15, 16, 50];

  new Chart(canvas, {
    type: "bar",
    data: {
      labels: names,
      datasets: [
        {
          label: "Số sản phẩm",
          data: counts,
        },
      ],
    },
    options: {
      maintainAspectRatio: false,
      plugins: {
        legend: { display: false },
      },
      scales: {
        y: {
          beginAtZero: true,
          title: {
            display: true,
            text: "Số sản phẩm",
          },
        },
      },
    },
  });

  statusEl.hidden = true;
}

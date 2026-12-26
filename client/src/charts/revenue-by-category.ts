import { Chart } from "chart.js/auto";
import { domMap } from "../dom";
import { fetchRevenueByCategory } from "../api/products.api";

const compact = new Intl.NumberFormat("vi-VN", { notation: "compact" });

export async function revenueByCategoryChart() {
  const canvasEl = domMap["chart-category"];
  const statusEl = domMap["category-status"];

  try {
    const rows = await fetchRevenueByCategory();
    const keys: (string | null)[] = rows.map((row) => row.ten_dm);
    const values: number[] = rows.map((row) => row.doanh_thu);

    if (Chart.getChart(canvasEl)) Chart.getChart(canvasEl)?.destroy();

    new Chart(canvasEl, {
      type: "bar",
      data: {
        labels: keys,
        datasets: [
          {
            label: "Doanh Thu",
            data: values,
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
              text: "Doanh Thu",
            },
            ticks: { callback: (value) => compact.format(Number(value)) },
          },
          x: {
            ticks: { autoSkip: false },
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

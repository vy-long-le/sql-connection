import { Chart } from "chart.js/auto";
import { domMap } from "../dom";
import { fetchRevenueByMonth } from "../api/products.api";

const compact = new Intl.NumberFormat("vi-VN", { notation: "compact" });

export async function revenueByMonthChart() {
  const canvasEl = domMap["chart-month"];
  const statusEl = domMap["month-status"];

  try {
    const rows = await fetchRevenueByMonth();
    const keys = rows.map((row) => row.nam_thang);
    const values = rows.map((row) => row.doanh_thu);

    let chart = Chart.getChart(canvasEl);

    if (chart) chart.destroy();

    new Chart(canvasEl, {
      type: "line",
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
        plugins: { legend: { display: false } },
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

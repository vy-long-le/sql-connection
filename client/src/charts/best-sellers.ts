import { Chart } from "chart.js/auto";
import { domMap } from "../dom";
import { fetchBestSellers } from "../api/products.api";

export async function bestSellersChart() {
  const canvasEl = domMap["chart-best-sellers"];
  const statusEl = domMap["best-status"];
  const limitInp = domMap["best-limit"];

  try {
    const limit = limitInp.value;
    const rows = await fetchBestSellers(limit);
    const names: (string | null)[] = rows.map((row) => row.ten_sp);
    const counts: number[] = rows.map((row) => row.tong_ban);

    if (Chart.getChart(canvasEl)) Chart.getChart(canvasEl)?.destroy();

    new Chart(canvasEl, {
      type: "bar",
      data: {
        labels: names,
        datasets: [
          {
            label: "Tổng Bán",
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
              text: "Tổng Bán",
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

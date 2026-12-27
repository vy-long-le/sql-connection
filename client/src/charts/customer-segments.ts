import { Chart } from "chart.js/auto";
import { domMap } from "../dom";
import { fetchCustomerSegment } from "../api/products.api";

export async function customerSegmentChart() {
  const canvasEl = domMap["chart-segments"];
  const statusEl = domMap["segments-status"];

  try {
    const rows = await fetchCustomerSegment();
    const keys = rows.map((row) => row.segment);
    const values = rows.map((row) => row.count);

    let chart = Chart.getChart(canvasEl);
    if (chart) chart.destroy();

    chart = new Chart(canvasEl, {
      type: "bar",
      data: {
        labels: keys,
        datasets: [
          {
            label: "Khách Hàng",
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
              text: "Khách Hàng",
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

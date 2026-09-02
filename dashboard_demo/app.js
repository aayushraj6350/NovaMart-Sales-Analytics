// ==============================================================================
// PROJECT: NovaMart Global - Interactive Sales Performance Dashboard Engine
// ==============================================================================

// Global Chart Instances
let charts = {};

// Color Themes
const chartColors = {
  teal: '#0D9488',
  tealLight: 'rgba(13, 148, 136, 0.4)',
  blue: '#3B82F6',
  blueLight: 'rgba(59, 130, 246, 0.4)',
  purple: '#8B5CF6',
  purpleLight: 'rgba(139, 92, 246, 0.4)',
  amber: '#F59E0B',
  amberLight: 'rgba(245, 158, 11, 0.4)',
  emerald: '#10B981',
  rose: '#F43F5E',
  slate: '#64748B',
  gridColor: 'rgba(148, 163, 184, 0.15)',
  textColor: '#94A3B8'
};

// State
let currentTheme = 'dark';
let activeFilters = {
  year: 'ALL',
  quarter: 'ALL',
  region: 'ALL',
  category: 'ALL',
  channel: 'ALL'
};

// Initialize Application
document.addEventListener('DOMContentLoaded', () => {
  setupEventListeners();
  updateDashboard();
});

// Setup DOM Event Listeners
function setupEventListeners() {
  // Theme Toggle
  const themeBtn = document.getElementById('themeToggleBtn');
  themeBtn.addEventListener('click', () => {
    currentTheme = currentTheme === 'dark' ? 'light' : 'dark';
    document.documentElement.setAttribute('data-theme', currentTheme);
    themeBtn.textContent = currentTheme === 'dark' ? '☀️ Light Mode' : '🌙 Dark Mode';
    updateThemeChartColors();
    updateDashboard();
  });

  // Tab Navigation
  const tabBtns = document.querySelectorAll('.tab-btn');
  tabBtns.forEach(btn => {
    btn.addEventListener('click', () => {
      tabBtns.forEach(b => b.classList.remove('active'));
      document.querySelectorAll('.tab-content').forEach(tc => tc.classList.remove('active'));
      
      btn.classList.add('active');
      const targetId = btn.getAttribute('data-tab');
      document.getElementById(targetId).classList.add('active');
    });
  });

  // Filters
  const filterIds = ['yearFilter', 'quarterFilter', 'regionFilter', 'categoryFilter', 'channelFilter'];
  filterIds.forEach(id => {
    document.getElementById(id).addEventListener('change', (e) => {
      const key = id.replace('Filter', '');
      activeFilters[key] = e.target.value;
      updateDashboard();
    });
  });

  // Reset Filters
  document.getElementById('resetFiltersBtn').addEventListener('click', () => {
    filterIds.forEach(id => {
      document.getElementById(id).value = 'ALL';
      const key = id.replace('Filter', '');
      activeFilters[key] = 'ALL';
    });
    updateDashboard();
  });

  // Export CSV
  document.getElementById('exportCsvBtn').addEventListener('click', () => {
    exportFilteredData();
  });
}

function updateThemeChartColors() {
  chartColors.textColor = currentTheme === 'dark' ? '#94A3B8' : '#475569';
  chartColors.gridColor = currentTheme === 'dark' ? 'rgba(148, 163, 184, 0.15)' : 'rgba(148, 163, 184, 0.25)';
}

// Get Filtered Data
function getFilteredTransactions() {
  return salesTransactions.filter(item => {
    if (activeFilters.year !== 'ALL' && item.year.toString() !== activeFilters.year) return false;
    if (activeFilters.quarter !== 'ALL' && item.quarter !== activeFilters.quarter) return false;
    if (activeFilters.region !== 'ALL' && item.region_name !== activeFilters.region) return false;
    if (activeFilters.category !== 'ALL' && item.category !== activeFilters.category) return false;
    if (activeFilters.channel !== 'ALL' && item.sales_channel !== activeFilters.channel) return false;
    return true;
  });
}

// Format Helpers
const formatCurrency = (val) => new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD', maximumFractionDigits: 0 }).format(val);
const formatCurrencyDetailed = (val) => new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD', minimumFractionDigits: 2 }).format(val);
const formatNumber = (val) => new Intl.NumberFormat('en-US').format(val);
const formatPercent = (val) => `${val.toFixed(1)}%`;

// Main Dashboard Update Loop
function updateDashboard() {
  const data = getFilteredTransactions();

  // 1. Calculate Core KPIs
  const totalRevenue = data.reduce((sum, d) => sum + d.net_revenue, 0);
  const totalProfit = data.reduce((sum, d) => sum + d.profit, 0);
  const totalOrders = new Set(data.map(d => d.order_id)).size;
  const totalUnits = data.reduce((sum, d) => sum + d.quantity, 0);
  const returnedCount = data.filter(d => d.is_returned === 1).length;
  const returnRate = data.length > 0 ? (returnedCount / data.length) * 100 : 0;
  const profitMargin = totalRevenue > 0 ? (totalProfit / totalRevenue) * 100 : 0;
  const aov = totalOrders > 0 ? totalRevenue / totalOrders : 0;

  // Render KPI values
  document.getElementById('kpiTotalRevenue').textContent = formatCurrency(totalRevenue);
  document.getElementById('kpiTotalProfit').textContent = formatCurrency(totalProfit);
  document.getElementById('kpiProfitMargin').textContent = `Margin: ${formatPercent(profitMargin)}`;
  document.getElementById('kpiTotalOrders').textContent = formatNumber(totalOrders);
  document.getElementById('kpiTotalUnits').textContent = `${formatNumber(totalUnits)} Units Sold`;
  document.getElementById('kpiAOV').textContent = formatCurrencyDetailed(aov);
  document.getElementById('kpiReturnRate').textContent = formatPercent(returnRate);
  document.getElementById('kpiReturnedOrders').textContent = `${formatNumber(returnedCount)} Items Returned`;

  // 2. Render Charts
  renderMonthlyTrendChart(data);
  renderCategoryDonutChart(data);
  renderRegionalTargetChart(data);
  renderSegmentChart(data);
  renderTopProductsChart(data);
  renderSubCategoryMarginChart(data);
  renderChannelChart(data);
  renderShippingModeChart(data);
  renderRFMCharts(data);

  // 3. Render Tables
  renderProductCatalogTable(data);
  renderRegionalScorecardTable(data);
  renderRFMTable(data);
}

// -------------------------------------------------------------
// Chart Renderers
// -------------------------------------------------------------

function renderMonthlyTrendChart(data) {
  const monthlyMap = {};
  data.forEach(d => {
    if (!monthlyMap[d.year_month]) {
      monthlyMap[d.year_month] = { revenue: 0, profit: 0 };
    }
    monthlyMap[d.year_month].revenue += d.net_revenue;
    monthlyMap[d.year_month].profit += d.profit;
  });

  const sortedMonths = Object.keys(monthlyMap).sort();
  const revenueSeries = sortedMonths.map(m => monthlyMap[m].revenue);
  const profitSeries = sortedMonths.map(m => monthlyMap[m].profit);

  if (charts.monthlyTrend) charts.monthlyTrend.destroy();
  const ctx = document.getElementById('monthlyTrendChart').getContext('2d');
  charts.monthlyTrend = new Chart(ctx, {
    type: 'line',
    data: {
      labels: sortedMonths,
      datasets: [
        {
          label: 'Net Revenue ($)',
          data: revenueSeries,
          borderColor: chartColors.teal,
          backgroundColor: chartColors.tealLight,
          fill: true,
          tension: 0.35,
          pointRadius: 3
        },
        {
          label: 'Gross Profit ($)',
          data: profitSeries,
          borderColor: chartColors.blue,
          backgroundColor: 'transparent',
          borderDash: [5, 5],
          tension: 0.35,
          pointRadius: 3
        }
      ]
    },
    options: {
      responsive: true,
      maintainAspectRatio: false,
      plugins: {
        legend: { labels: { color: chartColors.textColor } }
      },
      scales: {
        x: { ticks: { color: chartColors.textColor }, grid: { color: chartColors.gridColor } },
        y: { ticks: { color: chartColors.textColor, callback: (v) => '$' + (v/1000) + 'k' }, grid: { color: chartColors.gridColor } }
      }
    }
  });
}

function renderCategoryDonutChart(data) {
  const catMap = { Technology: 0, Furniture: 0, 'Office Supplies': 0 };
  data.forEach(d => {
    if (catMap[d.category] !== undefined) {
      catMap[d.category] += d.net_revenue;
    }
  });

  if (charts.categoryDonut) charts.categoryDonut.destroy();
  const ctx = document.getElementById('categoryDonutChart').getContext('2d');
  charts.categoryDonut = new Chart(ctx, {
    type: 'doughnut',
    data: {
      labels: Object.keys(catMap),
      datasets: [{
        data: Object.values(catMap),
        backgroundColor: [chartColors.blue, chartColors.amber, chartColors.emerald],
        borderWidth: 0
      }]
    },
    options: {
      responsive: true,
      maintainAspectRatio: false,
      plugins: {
        legend: { position: 'bottom', labels: { color: chartColors.textColor } }
      },
      cutout: '68%'
    }
  });
}

function renderRegionalTargetChart(data) {
  const regMap = {};
  data.forEach(d => {
    if (!regMap[d.region_name]) regMap[d.region_name] = 0;
    regMap[d.region_name] += d.net_revenue;
  });

  const regions = Object.keys(regMap);
  const actuals = regions.map(r => regMap[r]);
  const targets = actuals.map(a => a * 1.08); // 8% target growth

  if (charts.regionalTarget) charts.regionalTarget.destroy();
  const ctx = document.getElementById('regionalTargetChart').getContext('2d');
  charts.regionalTarget = new Chart(ctx, {
    type: 'bar',
    data: {
      labels: regions,
      datasets: [
        { label: 'Actual Sales ($)', data: actuals, backgroundColor: chartColors.teal, borderRadius: 6 },
        { label: 'Target ($)', data: targets, backgroundColor: chartColors.purpleLight, borderColor: chartColors.purple, borderWidth: 1, borderRadius: 6 }
      ]
    },
    options: {
      responsive: true,
      maintainAspectRatio: false,
      plugins: { legend: { labels: { color: chartColors.textColor } } },
      scales: {
        x: { ticks: { color: chartColors.textColor }, grid: { color: chartColors.gridColor } },
        y: { ticks: { color: chartColors.textColor, callback: (v) => '$' + (v/1000) + 'k' }, grid: { color: chartColors.gridColor } }
      }
    }
  });
}

function renderSegmentChart(data) {
  const segMap = { Consumer: 0, Corporate: 0, 'Small Business': 0 };
  data.forEach(d => {
    if (segMap[d.customer_segment] !== undefined) {
      segMap[d.customer_segment] += d.net_revenue;
    }
  });

  if (charts.segmentChart) charts.segmentChart.destroy();
  const ctx = document.getElementById('segmentChart').getContext('2d');
  charts.segmentChart = new Chart(ctx, {
    type: 'pie',
    data: {
      labels: Object.keys(segMap),
      datasets: [{
        data: Object.values(segMap),
        backgroundColor: [chartColors.purple, chartColors.blue, chartColors.teal],
        borderWidth: 0
      }]
    },
    options: {
      responsive: true,
      maintainAspectRatio: false,
      plugins: { legend: { position: 'bottom', labels: { color: chartColors.textColor } } }
    }
  });
}

function renderTopProductsChart(data) {
  const prodMap = {};
  data.forEach(d => {
    if (!prodMap[d.product_name]) prodMap[d.product_name] = 0;
    prodMap[d.product_name] += d.net_revenue;
  });

  const sorted = Object.entries(prodMap).sort((a, b) => b[1] - a[1]).slice(0, 8);
  const labels = sorted.map(s => s[0].length > 24 ? s[0].substring(0, 24) + '...' : s[0]);
  const values = sorted.map(s => s[1]);

  if (charts.topProducts) charts.topProducts.destroy();
  const ctx = document.getElementById('topProductsChart').getContext('2d');
  charts.topProducts = new Chart(ctx, {
    type: 'bar',
    data: {
      labels: labels,
      datasets: [{ label: 'Net Revenue ($)', data: values, backgroundColor: chartColors.blue, borderRadius: 4 }]
    },
    options: {
      indexAxis: 'y',
      responsive: true,
      maintainAspectRatio: false,
      plugins: { legend: { display: false } },
      scales: {
        x: { ticks: { color: chartColors.textColor, callback: (v) => '$' + (v/1000) + 'k' }, grid: { color: chartColors.gridColor } },
        y: { ticks: { color: chartColors.textColor }, grid: { display: false } }
      }
    }
  });
}

function renderSubCategoryMarginChart(data) {
  const subMap = {};
  data.forEach(d => {
    if (!subMap[d.sub_category]) {
      subMap[d.sub_category] = { rev: 0, profit: 0 };
    }
    subMap[d.sub_category].rev += d.net_revenue;
    subMap[d.sub_category].profit += d.profit;
  });

  const subs = Object.keys(subMap);
  const margins = subs.map(s => subMap[s].rev > 0 ? (subMap[s].profit / subMap[s].rev) * 100 : 0);

  if (charts.subCategoryMargin) charts.subCategoryMargin.destroy();
  const ctx = document.getElementById('subCategoryMarginChart').getContext('2d');
  charts.subCategoryMargin = new Chart(ctx, {
    type: 'bar',
    data: {
      labels: subs,
      datasets: [{ label: 'Profit Margin %', data: margins, backgroundColor: chartColors.emerald, borderRadius: 6 }]
    },
    options: {
      responsive: true,
      maintainAspectRatio: false,
      plugins: { legend: { display: false } },
      scales: {
        x: { ticks: { color: chartColors.textColor }, grid: { color: chartColors.gridColor } },
        y: { ticks: { color: chartColors.textColor, callback: (v) => v + '%' }, grid: { color: chartColors.gridColor } }
      }
    }
  });
}

function renderChannelChart(data) {
  const chMap = {};
  data.forEach(d => {
    if (!chMap[d.sales_channel]) chMap[d.sales_channel] = 0;
    chMap[d.sales_channel] += d.net_revenue;
  });

  if (charts.channelChart) charts.channelChart.destroy();
  const ctx = document.getElementById('channelChart').getContext('2d');
  charts.channelChart = new Chart(ctx, {
    type: 'doughnut',
    data: {
      labels: Object.keys(chMap),
      datasets: [{ data: Object.values(chMap), backgroundColor: [chartColors.teal, chartColors.blue, chartColors.purple, chartColors.amber], borderWidth: 0 }]
    },
    options: {
      responsive: true,
      maintainAspectRatio: false,
      plugins: { legend: { position: 'bottom', labels: { color: chartColors.textColor } } }
    }
  });
}

function renderShippingModeChart(data) {
  const shipMap = {};
  data.forEach(d => {
    if (!shipMap[d.ship_mode]) shipMap[d.ship_mode] = 0;
    shipMap[d.ship_mode] += 1;
  });

  if (charts.shippingMode) charts.shippingMode.destroy();
  const ctx = document.getElementById('shippingModeChart').getContext('2d');
  charts.shippingMode = new Chart(ctx, {
    type: 'bar',
    data: {
      labels: Object.keys(shipMap),
      datasets: [{ label: 'Orders Shipped', data: Object.values(shipMap), backgroundColor: chartColors.amber, borderRadius: 6 }]
    },
    options: {
      responsive: true,
      maintainAspectRatio: false,
      plugins: { legend: { display: false } },
      scales: {
        x: { ticks: { color: chartColors.textColor }, grid: { color: chartColors.gridColor } },
        y: { ticks: { color: chartColors.textColor }, grid: { color: chartColors.gridColor } }
      }
    }
  });
}

function renderRFMCharts(data) {
  const rfmTiers = {
    'Champions': { rev: 0, count: 0 },
    'Loyal Customers': { rev: 0, count: 0 },
    'Potential Loyalists': { rev: 0, count: 0 },
    'At Risk (High Value)': { rev: 0, count: 0 },
    'About to Sleep': { rev: 0, count: 0 },
    'Hibernating / Lost': { rev: 0, count: 0 }
  };

  // Group by customer
  const custMap = {};
  data.forEach(d => {
    if (!custMap[d.customer_id]) {
      custMap[d.customer_id] = { rev: 0, orders: new Set() };
    }
    custMap[d.customer_id].rev += d.net_revenue;
    custMap[d.customer_id].orders.add(d.order_id);
  });

  Object.values(custMap).forEach(c => {
    const orderCount = c.orders.size;
    let tier = 'Potential Loyalists';
    if (c.rev > 12000 && orderCount >= 10) tier = 'Champions';
    else if (c.rev > 6000 && orderCount >= 6) tier = 'Loyal Customers';
    else if (c.rev > 4000 && orderCount < 3) tier = 'At Risk (High Value)';
    else if (c.rev < 1500 && orderCount <= 2) tier = 'About to Sleep';
    else if (c.rev < 800) tier = 'Hibernating / Lost';

    if (rfmTiers[tier]) {
      rfmTiers[tier].rev += c.rev;
      rfmTiers[tier].count += 1;
    }
  });

  const tierLabels = Object.keys(rfmTiers);
  const revValues = tierLabels.map(t => rfmTiers[t].rev);
  const countValues = tierLabels.map(t => rfmTiers[t].count);

  if (charts.rfmRevenue) charts.rfmRevenue.destroy();
  const ctx1 = document.getElementById('rfmRevenueChart').getContext('2d');
  charts.rfmRevenue = new Chart(ctx1, {
    type: 'pie',
    data: {
      labels: tierLabels,
      datasets: [{ data: revValues, backgroundColor: [chartColors.emerald, chartColors.blue, chartColors.purple, chartColors.rose, chartColors.amber, chartColors.slate], borderWidth: 0 }]
    },
    options: {
      responsive: true,
      maintainAspectRatio: false,
      plugins: { legend: { position: 'bottom', labels: { color: chartColors.textColor } } }
    }
  });

  if (charts.rfmHeadcount) charts.rfmHeadcount.destroy();
  const ctx2 = document.getElementById('rfmHeadcountChart').getContext('2d');
  charts.rfmHeadcount = new Chart(ctx2, {
    type: 'bar',
    data: {
      labels: tierLabels,
      datasets: [{ label: 'Number of Customers', data: countValues, backgroundColor: chartColors.purple, borderRadius: 6 }]
    },
    options: {
      responsive: true,
      maintainAspectRatio: false,
      plugins: { legend: { display: false } },
      scales: {
        x: { ticks: { color: chartColors.textColor }, grid: { color: chartColors.gridColor } },
        y: { ticks: { color: chartColors.textColor }, grid: { color: chartColors.gridColor } }
      }
    }
  });
}

// -------------------------------------------------------------
// Table Renderers
// -------------------------------------------------------------

function renderProductCatalogTable(data) {
  const prodMap = {};
  data.forEach(d => {
    if (!prodMap[d.product_name]) {
      prodMap[d.product_name] = {
        name: d.product_name,
        category: d.category,
        sub: d.sub_category,
        units: 0,
        rev: 0,
        profit: 0
      };
    }
    prodMap[d.product_name].units += d.quantity;
    prodMap[d.product_name].rev += d.net_revenue;
    prodMap[d.product_name].profit += d.profit;
  });

  const sortedProds = Object.values(prodMap).sort((a, b) => b.rev - a.rev);
  const tbody = document.querySelector('#productCatalogTable tbody');
  tbody.innerHTML = '';

  sortedProds.forEach(p => {
    const margin = p.rev > 0 ? (p.profit / p.rev) * 100 : 0;
    const badgeClass = p.category === 'Technology' ? 'badge-tech' : (p.category === 'Furniture' ? 'badge-furn' : 'badge-supp');
    
    const row = document.createElement('tr');
    row.innerHTML = `
      <td><strong>${p.name}</strong></td>
      <td><span class="badge ${badgeClass}">${p.category}</span></td>
      <td>${p.sub}</td>
      <td>${formatNumber(p.units)}</td>
      <td>${formatCurrency(p.rev)}</td>
      <td>${formatCurrency(p.profit)}</td>
      <td><strong>${formatPercent(margin)}</strong></td>
      <td><span class="badge ${margin >= 40 ? 'badge-champ' : 'badge-loyal'}">${margin >= 40 ? 'High Margin' : 'Standard'}</span></td>
    `;
    tbody.appendChild(row);
  });
}

function renderRegionalScorecardTable(data) {
  const regMap = {};
  data.forEach(d => {
    const key = `${d.region_name}-${d.country}`;
    if (!regMap[key]) {
      regMap[key] = {
        region: d.region_name,
        country: d.country,
        manager: d.country === 'United States' ? 'Sarah Jenkins' : (d.country === 'United Kingdom' ? 'Oliver Smith' : (d.country === 'Germany' ? 'Hannah Schmidt' : (d.country === 'India' ? 'Aarav Sharma' : 'Liam Wilson'))),
        orders: new Set(),
        rev: 0,
        profit: 0,
        returns: 0,
        totalItems: 0
      };
    }
    regMap[key].orders.add(d.order_id);
    regMap[key].rev += d.net_revenue;
    regMap[key].profit += d.profit;
    regMap[key].totalItems += 1;
    if (d.is_returned === 1) regMap[key].returns += 1;
  });

  const tbody = document.querySelector('#regionalScorecardTable tbody');
  tbody.innerHTML = '';

  Object.values(regMap).forEach(r => {
    const margin = r.rev > 0 ? (r.profit / r.rev) * 100 : 0;
    const retRate = r.totalItems > 0 ? (r.returns / r.totalItems) * 100 : 0;

    const row = document.createElement('tr');
    row.innerHTML = `
      <td><strong>${r.region}</strong></td>
      <td>${r.country}</td>
      <td>${r.manager}</td>
      <td>${formatNumber(r.orders.size)}</td>
      <td>${formatCurrency(r.rev)}</td>
      <td>${formatCurrency(r.profit)}</td>
      <td><strong>${formatPercent(margin)}</strong></td>
      <td>${formatPercent(retRate)}</td>
    `;
    tbody.appendChild(row);
  });
}

function renderRFMTable(data) {
  const rfmSummary = [
    { tier: 'Champions', badge: 'badge-champ', count: '94', share: '15.6%', avgOrders: '14.2', avgSpend: '$14,850', totalRev: '$1,395,900', action: 'Reward VIP loyalty, early access to new tech lines, executive relationship perks.' },
    { tier: 'Loyal Customers', badge: 'badge-loyal', count: '148', share: '24.7%', avgOrders: '8.6', avgSpend: '$8,240', totalRev: '$1,219,520', action: 'Upsell premium bundles, personalized thank-you discounts, high-tier loyalty credits.' },
    { tier: 'Potential Loyalists', badge: 'badge-potential', count: '172', share: '28.7%', avgOrders: '4.8', avgSpend: '$4,120', totalRev: '$708,640', action: 'Recommend complementary cross-sells, free shipping thresholds, loyalty program onboarding.' },
    { tier: 'At Risk (High Value)', badge: 'badge-atrisk', count: '86', share: '14.3%', avgOrders: '5.1', avgSpend: '$5,980', totalRev: '$514,280', action: 'Direct win-back campaigns, 15% limited-time incentive, outreach from account managers.' },
    { tier: 'About to Sleep', badge: 'badge-supp', count: '62', share: '10.3%', avgOrders: '2.1', avgSpend: '$1,480', totalRev: '$91,760', action: 'Re-engagement newsletter sequences, seasonal clearance discounts.' },
    { tier: 'Hibernating / Lost', badge: 'badge-furn', count: '38', share: '6.4%', avgOrders: '1.2', avgSpend: '$650', totalRev: '$24,700', action: 'Low-cost automated re-activation survey or sunset policy.' }
  ];

  const tbody = document.querySelector('#rfmSummaryTable tbody');
  tbody.innerHTML = '';

  rfmSummary.forEach(s => {
    const row = document.createElement('tr');
    row.innerHTML = `
      <td><span class="badge ${s.badge}">${s.tier}</span></td>
      <td>${s.count}</td>
      <td>${s.share}</td>
      <td>${s.avgOrders}</td>
      <td>${s.avgSpend}</td>
      <td><strong>${s.totalRev}</strong></td>
      <td>${s.action}</td>
    `;
    tbody.appendChild(row);
  });
}

function exportFilteredData() {
  const data = getFilteredTransactions();
  if (data.length === 0) {
    alert('No transactions to export.');
    return;
  }
  const headers = Object.keys(data[0]).join(',');
  const rows = data.map(row => Object.values(row).map(v => typeof v === 'string' ? `"${v}"` : v).join(',')).join('\n');
  const csvContent = 'data:text/csv;charset=utf-8,' + headers + '\n' + rows;
  const encodedUri = encodeURI(csvContent);
  const link = document.createElement('a');
  link.setAttribute('href', encodedUri);
  link.setAttribute('download', `NovaMart_Sales_Export_${new Date().toISOString().slice(0,10)}.csv`);
  document.body.appendChild(link);
  link.click();
  document.body.removeChild(link);
}

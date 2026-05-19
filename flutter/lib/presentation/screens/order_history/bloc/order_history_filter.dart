enum OrderHistoryFilter {
  all('All Orders'),
  ongoing('Ongoing'),
  completed('Completed'),
  cancelled('Cancelled');

  final String label;

  const OrderHistoryFilter(this.label);
}

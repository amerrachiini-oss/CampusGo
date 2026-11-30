import EmptyState from '../../components/EmptyState';

export default function OrdersScreen() {
  return (
    <EmptyState
      icon="receipt-outline"
      title="No orders yet"
      message="Your campus orders and their live status will appear here."
    />
  );
}

import EmptyState from '../../components/EmptyState';

export default function DriverHistoryScreen() {
  return (
    <EmptyState
      icon="time-outline"
      title="No deliveries yet"
      message="Your completed deliveries, ratings and feedback will appear here."
    />
  );
}

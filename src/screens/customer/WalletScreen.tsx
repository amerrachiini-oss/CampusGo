import EmptyState from '../../components/EmptyState';

export default function WalletScreen() {
  return (
    <EmptyState
      icon="wallet-outline"
      title="Campus Wallet"
      message="Your USD and L.L. balances and loyalty points will appear here."
    />
  );
}

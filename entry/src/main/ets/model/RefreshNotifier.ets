let refreshVersion: number = 0;

export function markRefresh(): void {
  refreshVersion = refreshVersion + 1;
}

export function getRefreshVersion(): number {
  return refreshVersion;
}

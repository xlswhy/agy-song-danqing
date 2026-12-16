export function pageInstallSongBloomRuntime(owner, hash) {
  const previous = globalThis.__agySongBloomRuntime;
  if (previous?.owner > owner) return 'superseded';
  if (previous?.owner === owner && previous?.hash === hash) return true;
  previous?.dispose?.();

  let disposed = false;
  let effect = null;
  let timer = 0;

  const api = {
    owner,
    hash,
    sync() {
      if (!disposed) effect?.sync();
    },
    dispose() {
      if (disposed) return;
      disposed = true;
      clearInterval(timer);
      effect?.dispose();
      effect = null;
      if (globalThis.__agySongBloomRuntime === api) delete globalThis.__agySongBloomRuntime;
    },
  };
  globalThis.__agySongBloomRuntime = api;

  try {
    const instance = window.AgySongBloom.create({
      hostId: 'agy-song-bloom',
      storagePrefix: 'agy-song-bloom',
    });
    effect = instance;
    Promise.resolve(instance.mount()).catch(() => {
      instance.dispose();
      if (effect === instance) effect = null;
      clearInterval(timer);
      if (globalThis.__agySongBloomRuntime === api) delete globalThis.__agySongBloomRuntime;
    });
  } catch {
    if (globalThis.__agySongBloomRuntime === api) delete globalThis.__agySongBloomRuntime;
    return 'error';
  }

  timer = setInterval(api.sync, 1200);
  api.sync();
  return true;
}

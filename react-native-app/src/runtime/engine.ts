const runtimeGlobal = globalThis as typeof globalThis & {HermesInternal?: unknown};

export const javascriptEngine = runtimeGlobal.HermesInternal ? 'Hermes' : 'JavaScriptCore';
export const isHermesEnabled = javascriptEngine === 'Hermes';

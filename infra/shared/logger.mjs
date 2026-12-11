/**
 * @typedef {"INFO" | "WARNING" | "ERROR"} LogSeverity
 */

/**
 * @typedef {object} Logger
 * @property {(message: string, fields?: Record<string, unknown>) => void} info
 * @property {(message: string, fields?: Record<string, unknown>) => void} warn
 * @property {(message: string, fields?: Record<string, unknown>) => void} error
 * @property {(extraFields: Record<string, unknown>) => Logger} child
 */

/**
 * Normalizes an unknown thrown value into structured log fields.
 *
 * @param {unknown} err
 * @returns {Record<string, unknown>}
 */
export function serializeError(err) {
  if (err instanceof Error) {
    const out = {
      error: err.message,
      errorName: err.name
    };
    if (err.stack) {
      out.stack = err.stack;
    }
    return out;
  }
  return { error: String(err) };
}

/**
 * Removes undefined values so Cloud Logging payloads stay clean.
 *
 * @param {Record<string, unknown>} obj
 * @returns {Record<string, unknown>}
 */
function compactFields(obj) {
  /** @type {Record<string, unknown>} */
  const out = {};
  for (const [key, value] of Object.entries(obj)) {
    if (value !== undefined) {
      out[key] = value;
    }
  }
  return out;
}

/**
 * Creates a zero-dependency structured JSON logger compatible with GCP Cloud Logging.
 *
 * @param {Record<string, unknown>} [baseFields]
 * @param {{ writeOut?: (line: string) => void, writeErr?: (line: string) => void }} [options]
 * @returns {Logger}
 */
export function createLogger(baseFields = {}, options = {}) {
  const writeOut = options.writeOut ?? ((line) => process.stdout.write(`${line}\n`));
  const writeErr = options.writeErr ?? ((line) => process.stderr.write(`${line}\n`));
  const base = compactFields(baseFields);

  /**
   * @param {LogSeverity} severity
   * @param {string} message
   * @param {Record<string, unknown>} [fields]
   */
  function emit(severity, message, fields = {}) {
    const payload = {
      severity,
      message,
      ...base,
      ...compactFields(fields)
    };
    const line = JSON.stringify(payload);
    if (severity === "ERROR" || severity === "WARNING") {
      writeErr(line);
    } else {
      writeOut(line);
    }
  }

  return {
    info(message, fields) {
      emit("INFO", message, fields);
    },
    warn(message, fields) {
      emit("WARNING", message, fields);
    },
    error(message, fields) {
      emit("ERROR", message, fields);
    },
    child(extraFields) {
      return createLogger({ ...base, ...compactFields(extraFields) }, { writeOut, writeErr });
    }
  };
}

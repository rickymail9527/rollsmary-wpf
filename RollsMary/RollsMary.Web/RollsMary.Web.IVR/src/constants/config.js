export const publicKeySC =
  "BgIAAACkAABSU0ExAAQAAAEAAQBHpmHGiJOnYAdxpvGJOEYw39WQwHFWtjAlEki+qS9KmDuaF/K4blZHpN3Woa9Q9YQgqF5XPon+J63Kdwpa8PDOy8m1z3u8NhToOJ7A4p8yMAhC+DBSaOcAMIhqCtfQsyiIN5sSQEUDRs5Qb1NnovD1W4nJn4BrblZ0ibXSnr6gqw==";

export function getLicenseKey(sys_source) {
  let wLicenseKey;
  switch (sys_source) {
    case "TG":
      wLicenseKey = "9cca66dc-7539-40b0-b2e2-e980c5402a5e";
      break;

    case "SUN":
      wLicenseKey = "cc944270-fa49-404b-b602-1473f6e117dd";
      break;

    case "SUNTRIP":
      wLicenseKey = "cc944270-fa49-404b-b602-1473f6e117dd";
      break;

    case "BTM":
      wLicenseKey = "42e1b32782cf58bc453499d5177c6c7d";
      break;

    default:
      wLicenseKey = "";
  }
  return wLicenseKey;
}

export const api_root = "http://localhost:8887";

export const initialState = {
  remainTime: {
    params: null,
    response: null,
    error: null,
    isSuccess: null,
    isFetching: null
  },
  verifyResult: {
    params: null,
    response: null,
    error: null,
    isSuccess: null,
    isPosting: null
  },
  resetOTPResult: {
    params: null,
    response: null,
    error: null,
    isSuccess: null,
    isPosting: null
  }
};

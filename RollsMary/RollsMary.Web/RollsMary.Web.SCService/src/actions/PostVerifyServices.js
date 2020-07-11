import { callApi, getAPIConfig } from "../utils/apiUtils";
import { apisc_root, getPublicKey, getLicenseKey } from "../constants/config";
import { PostVerify as PostVerifyActions } from "../constants/actionTypes";
import { JSEncrypt } from "jsencrypt";

export function PostVerify(params) {
  console.log("PostVerify", params);

  const encrypt = new JSEncrypt();
  encrypt.setPublicKey(getPublicKey(params.sys_source));

  let encryptoPasswd = params.ivrpwd
    ? encrypt.encrypt(params.ivrpwd)
    : encrypt.encrypt(
        params.ivrPassword1 +
          params.ivrPassword2 +
          params.ivrPassword3 +
          params.ivrPassword4
      );
  let encryptoNewPasswd = encrypt.encrypt(params.NewPW);

  const encryptedOTP = encrypt.encrypt(params.wOneTimePassword);

  const url = apisc_root + "/apiSC/v1/SetVerifyAllPassV2/";
  const urlV2 = apisc_root + "/apiSC/v2/SetVerifyAllPassV2/";
  let jsonBody;

  jsonBody = {
    license_key: getLicenseKey(params.sys_source),
    wOneTimePassword: encryptedOTP,
    wIVRPassword: encryptoPasswd,
    wIVRPasswordNew:
      params.sys_function === "IVR_RESET" ||
      params.sys_function === "IVR_CHANGE"
        ? encryptoNewPasswd
        : null,
    sys_source: params.sys_source,
    sys_function: params.sys_function,
    wRequestID: params.requestId,
    wNotifyUrl: params.notifyURL
  };

  console.log("body", jsonBody);

  let config = getAPIConfig("POST", jsonBody);

  // console.log("postVerifyData");
  // console.log(config)

  return callApi(
    params.version = "V2" ? urlV2 : url,
    config,
    postVerifyDataRequest(params),
    postVerifyDataSuccess,
    postVerifyDataFail
  );
}

function postVerifyDataRequest(params) {
  return { type: PostVerifyActions.POST_VERIFY_DATA_REQUEST, params };
}

function postVerifyDataSuccess(response) {
  return { type: PostVerifyActions.POST_VERIFY_DATA_SUCCESS, response };
}

function postVerifyDataFail(error) {
  return { type: PostVerifyActions.POST_VERIFY_DATA_FAIL, error };
}

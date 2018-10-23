import { callApi, getAPIConfig } from "../utils/apiUtils";
import { apisc_root, getPublicKey, getLicenseKey } from "../constants/config";
import { PostVerify as PostVerifyActions } from "../constants/actionTypes";
import { JSEncrypt } from "jsencrypt";

export function PostVerify(params) {
  const encrypt = new JSEncrypt();
  encrypt.setPublicKey(getPublicKey(params.sys_source));

  let encryptoPasswd=params.ivrpwd?encrypt.encrypt(params.ivrpwd):encrypt.encrypt(params.ivrPassword1+params.ivrPassword2+params.ivrPassword3+params.ivrPassword4);

  const encryptedOTP=encrypt.encrypt(params.wOneTimePassword);

  const url = apisc_root + "/apiSC/v1/SetVerifyAllPassV2/";
  let jsonBody;

  switch (params.sys_source) {
    case "SUN":
      jsonBody = {
        license_key: getLicenseKey(params.sys_source),
        wOneTimePassword: encryptedOTP,
        wIVRPassword :encryptoPasswd,
        sys_source: params.sys_source,
        wRequestID: params.requestId
      };

      break;

    case "TG":
    case "SUNTRIP":
      jsonBody = {
        license_key: getLicenseKey(params.sys_source),
        wOneTimePassword: encryptedOTP,
        sys_source: params.sys_source,
        wRequestID : params.requestId
      };

      break;

    case "BTM":
      jsonBody = {
        license_key: getLicenseKey(params.sys_source),
        sys_source: params.sys_source,
        wRequestID: params.requestid,
        wIVRPassword: encryptoPasswd,
        wIVRPasswordNew: "",
        wOneTimePassword: ""
      };
      break;

    default:
      jsonBody = {};
  }

  let config = getAPIConfig("POST", jsonBody);

  // console.log("postVerifyData");
  // console.log(config)

  return callApi(
    url,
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

import KeyMirror from 'keymirror';


export const Text = KeyMirror ({
  SET_FIELD_VALUE:null,
})

export const ALERT = KeyMirror ({
  PAGE_LOCK:null,
  SHOW_ALERT:null,
  HIDE_ALERT:null,
})

export const CAPTCHA = KeyMirror ({
  SET_VALIDATION_CODE:null,
  SET_VALIDATION_CODE_MSG:null,
})

export const OTP = KeyMirror ({
  RESET_OTP_REQUEST: null,
  RESET_OTP_SUCCESS: null,
  RESET_OTP_FAIL: null,

  REMAIN_TIME_REQUEST: null,
  REMAIN_TIME_SUCCESS: null,
  REMAIN_TIME_FAIL: null,

  DECREASE_COUNTER:null,
  SET_COUNTER_ID:null,
})

export const GET_BTMREQUEST = KeyMirror ({

  REQUEST: null,
  SUCCESS: null,
  FAIL: null,

});



export const PostVerify = KeyMirror ({
  POST_VERIFY_DATA_RETRY: null,
  POST_VERIFY_DATA_REQUEST: null,
  POST_VERIFY_DATA_SUCCESS: null,
  POST_VERIFY_DATA_FAIL: null,
});

export const PostLog = KeyMirror ({
  POST_LOG_DATA_RETRY: null,
  POST_LOG_DATA_REQUEST: null,
  POST_LOG_DATA_SUCCESS: null,
  POST_LOG_DATA_FAIL: null,
});

export const GetAgentInfo = KeyMirror ({
  GET_AGENT_INFO: null,
  GET_AGENT_INFO_REQUEST: null,
  GET_AGENT_INFO_SUCCESS: null,
  GET_AGENT_INFO_FAIL: null,
});
import KeyMirror from 'keymirror';


export const Text = KeyMirror ({
  SET_FIELD_VALUE:null,
})

export const ALERT = KeyMirror ({
  HIDE_ALERT:null,
  SHOW_ALERT:null,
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


export const SunFinance = KeyMirror ({

  GET_REQUESTID_REMAIN_TIME_REQUEST: null,
  GET_REQUESTID_REMAIN_TIME_SUCCESS: null,
  GET_REQUESTID_REMAIN_TIME_FAIL: null,
  
  POST_VERIFY_DATA_FAIL: null,
  POST_VERIFY_DATA_REQUEST: null,
  POST_VERIFY_DATA_SUCCESS: null,

  RESET_OTP_REQUEST: null,
  RESET_OTP_SUCCESS: null,
  RESET_OTP_FAIL: null,

  DECREASE_COUNTER:null,

  SET_COUNTER_ID:null,

  SET_VALIDATION_CODE:null,

  SET_FIELD_VALUE:null,

  HIDE_ALERT:null,
  SHOW_ALERT:null,

  SET_VALIDATION_CODE_MSG:null
});

export const SubmitExpense = KeyMirror ({

  GET_BTMREQUEST_REQUEST: null,
  GET_BTMREQUEST_SUCCESS: null,
  GET_BTMREQUEST_FAIL: null,

  SET_VALUE:null,

});


export const PostVerify = KeyMirror ({
  POST_VERIFY_DATA_RETRY: null,
  POST_VERIFY_DATA_REQUEST: null,
  POST_VERIFY_DATA_SUCCESS: null,
  POST_VERIFY_DATA_FAIL: null,
});
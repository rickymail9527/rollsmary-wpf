import KeyMirror from 'keymirror';

export const Kpi = KeyMirror ({

    GETAGENTSUMMARYDETAIL_REQUEST: null,
    GETAGENTSUMMARYDETAIL_SUCCESS: null,
    GETAGENTSUMMARYDETAIL_FAILURE: null
});

export const Auth = KeyMirror ({
    LOGIN_REQUEST: null,
    LOGIN_SUCCESS: null,
    LOGIN_FAILURE: null,
    LOGIN_EXPIRED: null,

    LOGOUT_REQUEST: null,
    LOGOUT_SUCCESS: null,
    LOGOUT_FAILURE: null
});

export const Ui = KeyMirror ({  
    SET_NOTIFICATIONMSG_REQUEST: null
})
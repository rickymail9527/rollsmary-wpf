// import {
//     USERS_REQUEST,
//     USERS_SUCCESS,
//     USERS_FAILURE
// } from "../actions/SunTripServices";

// const defaultState={
//     data:[]
// };

// export default function IVRAuth(state = defaultState, action) {
//     const _result = action.data;
//     switch (action.type) {
//         case USERS_REQUEST:
//         case USERS_SUCCESS:
//         case USERS_FAILURE:
//             return Object.assign({}, state, {
//                 [action.page]: users(state[action.page], action)
//             });
//         default:
//             return state;
//     }
// }
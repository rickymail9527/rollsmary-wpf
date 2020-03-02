// basic
import stringFormat from 'string-format';

// config
import { Config } from '../constants/config';
import { Auth as AuthActions, Ui as UiActions } from '../constants/actionTypes';

// services
import { Utils } from '../utils/utils';
import _ from 'lodash';

// language
import Counterpart from 'counterpart';

export class ServiceBase {

    request( req, useJwt = false ) {
        return this._doRequest( req, useJwt );
    }

    fileUploadRequest( req, body, useJwt = false ) {
        return this._doRequest( req, useJwt, '' , body );
    }

    _doRequest( req, useJwt = false, contentType = 'application/json', body='' ) {

        if ( useJwt && ( req.jwt === '' || req.jwt === undefined ))
            return dispatch => {
                dispatch({
                    type: req.actions.failure,
                    error: new Error('MissingUserToken')
                });
            };

        if ( body === '' ) {
            body = req.method !== 'get' ? JSON.stringify( req.params ) : undefined
        }

        let headers = useJwt ? {
                'jwt': req.jwt,
                'Authorization': `Bearer ${req.jwt}`
            } : {
                // 'appId': Config.APP_ID,
                // 'version': Config.APP_VERSION
            }

        if ( contentType !== '' ) {
            headers = {...headers, 'Content-Type': contentType }
        }
		
        return dispatch => {
            dispatch({
                type: req.actions.request,
                data: req.params
            });

            return fetch( stringFormat(
                        Config.API_BASE_URL, {
                            'host': Utils.getHost()
                        }
                    ) + req.url, {
                    method: req.method,
                    headers,
                    body
                })
            .then( Utils.checkStatus )
            .then( Utils.parseJSON )
            .then( json => {
                req.actions.success = [].concat( req.actions.success );
                _.each( req.actions.success, function( value ) {
                    dispatch({
                        type: value,
                        data: json
                    });
                });
            })
            .catch( error => {
                    const response = error.response;                    
                    if ( response ) {
                        // non JSON error                        
                        if (response.status !== 400) {
                            dispatch({
                                type: req.actions.failure,
                                data: error
                            });
                            dispatch({
                                type: UiActions.SET_NOTIFICATIONMSG_REQUEST,
                                data: error.message + ` (${response.status})`
                            });
                        } else {
                            Utils.parseJSON( response )
                            .then( function( json ) {
                                error.status = response.status;
                                error.statusText = response.statusText;                                
                                error.message = Counterpart( `Errors.serverErrors.${ json.wMsgNo }`, { fallback: json.wMsg } );
                                if ( response.status === 400 && ( json.wMsgNo === 110101 || json.wMsgNo === 11110 || json.wMsgNo === 50105 )) {
                                    dispatch({
                                        type: AuthActions.LOGIN_EXPIRED,
                                        error: error
                                    });
                                }
                                dispatch({
                                    type: req.actions.failure,
                                    data: error
                                });
                                dispatch({
                                    type: UiActions.SET_NOTIFICATIONMSG_REQUEST,
                                    data: error.message
                                })
                            });
                        }
                    } else {
                        dispatch({
                            type: req.actions.failure,
                            data: error
                        });
                    }
                }
            );
        };
    }
}

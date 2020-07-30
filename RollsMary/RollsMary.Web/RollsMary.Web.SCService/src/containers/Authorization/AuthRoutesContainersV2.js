import React, { Component } from "react";
import { getPrivateKey } from "../../constants/config";
import queryString from "query-string";
import { connect } from "react-redux";
import { JSEncrypt } from "jsencrypt";

import SfPageLock from "../../components/PageLock";
import { pageLock, showAlert, hideAlert } from "../../actions/AlertServices";
import strings from "../../constants/lang";
import convertSCToken from "../../utils/convertSCToken";


class AuthRoutesContainers extends Component {
  componentDidMount() {

 

    const params = queryString.parse(this.props.location.search);

    const decrypt = new JSEncrypt();
    decrypt.setPrivateKey(getPrivateKey("SCSERVICE"));
    var uncrypted_s = decrypt.decrypt(params.sctoken);   
    // console.log(uncrypted_s);
    if (uncrypted_s) {
      // console.log(convertSCToken(uncrypted_s))
      var uncrypted = convertSCToken(uncrypted_s)
      this.setState({ sctoken: JSON.parse(uncrypted) });

       console.log(JSON.parse(uncrypted));
      // console.log("=======================");

      switch (JSON.parse(uncrypted).sys_function) {
        case "IVR_PARTIAL":
          this.props.history.push("/AUTH_FIVR_OTP" + this.props.location.search);
          break
        case "SETAUTH":
        case "SETTRANSFERCENTRE":
        case "SET_AUTH_ACCESS":
        case "SET_AGENT_AUTH":
        case "RESERVATION_IVR":
          this.props.history.push("/AUTH_IVR_OTP" + this.props.location.search, "V2");
          break;
        case "QR_EXPENSE":
        case "SETCREDIT":
        // case "SET_NOTIFY_DATE":
        // case "SET_DNAGENT_PROFILE":
        // case "SET_OVERDUE_APPROVAL":
        // case "SET_DNAGENT_DEFAULT_SET":
        // case "SET_AGENT_CALL_PERIOD":
        // case "SET_AGENT_CUST_CREDIT":
        case "SET_AG_OVERDUE_MARKER_SET":
        case "SET_AG_CONDITION_SET":
        case "SET_AG_COMMSET":
        case "SET_AG_COMMSET_LOCATION":
        case "SET_AG_COMMSET_COMP":
        case "SET_AG_COMMSET_CURRCODE":
        case "SET_AG_BPLAYRATIO":
        case "SET_AG_BPLAYRATIO_COMP":
        case "SET_AG_SELF_CONDITIONSET":
        case "SET_AG_DOWN_CONDITIONSET":
        case "SET_AG_HOLD_CHIP_TRAN":
        case "SET_AG_CANCEL_HOLD_CHIP_TRAN":
        case "SET_AG_CREDIT_SET" :
        case "SET_AG_ENABLE_APPS_SETTING" :
          this.props.history.push(
            "/AUTH_IVR_CAPTCHA" + this.props.location.search
          );
          break;
        case "IVR_RESET":
          this.props.history.push(
            "/AUTH_RESET_FIVR_OTP" + this.props.location.search
          );
          break;
        case "IVR_CHANGE":
          this.props.history.push(
            "/AUTH_CHANGE_FIVR_OTP" + this.props.location.search
          );
          break;
        case "SYNC_EXPENSE_V2":
        case "SETEXPTRANSFER_V2":
          this.props.history.push("/AUTH_CAPTCHA" + this.props.location.search);
          break;
        default:
          this.props.pageLock();
          break;
      }
    } else {
      this.props.pageLock();
    }
  }

  componentDidUpdate(prevProps, prevState) {
    if (this.props.pagelock === true) {
      this.props.showAlert("", strings.errorOccur);
    }
  }

  render() {
    const params = queryString.parse(this.props.location.search);
    let { lang_code } = params;

    let contentComponent;

    contentComponent = (
      <SfPageLock
        langCode={lang_code}
        msgheader={this.props.msgheader}
        msg={this.props.msg}
        showAlert={this.props.showAlert}
        hideAlert={this.props.hideAlert}
        showAlertFlag={this.props.showAlertFlag}
        history={this.props.history}
      />
    );

    return (
      <div className="firstDiv">
        <div className="mainDiv" id="mainDiv">
          <canvas id="textCanvas" ref="textCanvas1" />
          <input type="hidden" id="valnumber" name="valnumber" />
          {contentComponent}
        </div>
      </div>
    );
  }
}

function mapStateToProps(state) {
  const { pagelock, msgheader, msg, showAlertFlag } = state.AlertStore;

  return {
    pagelock,
    msgheader,
    msg,
    showAlertFlag
  };
}

function mapDispatchToProps(dispatch) {
  return { 
    pageLock: () => {
      dispatch(pageLock());
    },
    showAlert: (msgheader, msg) => {
      dispatch(showAlert(msgheader, msg));
    },
    hideAlert: () => {
      dispatch(hideAlert());
    }
  };
}

export default connect(
  mapStateToProps,
  mapDispatchToProps
)(AuthRoutesContainers);

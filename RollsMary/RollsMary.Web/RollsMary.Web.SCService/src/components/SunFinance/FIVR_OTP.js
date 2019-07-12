import React, { Component } from "react";
import PropTypes from "prop-types";
import "../../scss/SunFinance.css";
import strings from "../../constants/lang";
import AlertConfirm from "../AlertConfirm/AlertConfirm";
import Loading from "../../components/Loading";
import trimReqID from "../../utils/trimReqID";
import { rtnMsgTitle, rtnMsg } from "../../utils/apiUtils"

export default class FIVR_OTP extends Component {
  componentDidUpdate(prevProps, prevState) {
    // if (
    //   this.props.verifyResult.processState !==
    //     prevProps.verifyResult.processState &&
    //   this.props.verifyResult.processState === 2 &&
    //   this.props.verifyResult.response.wSuccess
    // ) {
    //   this.props.history.push(this.props.successurl);
    //   // this.props.showAlert("", strings.success);
    // }

    if (
      prevProps.verifyResult !== this.props.verifyResult &&
      this.props.verifyResult.processState === 3
    ) {
      this.props.showAlert(this.getAlertMsgTitle(), this.getAlertMsgBody());
    }
  }

  handleFocus = e => {
    e.target.select();
  };

  getAlertMsgTitle = () => {
    return rtnMsgTitle(this.props.verifyResult.error.wMsgNo) 
  };

  getAlertMsgBody = () => {
    return rtnMsg(this.props.verifyResult.error.wMsgNo)
  };

  getText = (sys_function, textType) => {
    switch (sys_function) {
      case "IVR_PARTIAL":
        if (textType === "title") {
          // TODO: to be amended later
          return this.props.agentCName && this.props.agentCode ? (
            <span>{`${this.props.agentCode} | ${this.props.agentCName}`}</span>
          ) : (
            ""//"AA組 9999 | 陳一一"
          );
        }
        break;
      default:
        return "";
    }
  };

  render() {
    strings.setLanguage(this.props.langCode);

    return (
      <div style={{ position: "relative" }}>
        <form noValidate onSubmit={this.props.handleSubmit}>
          {/* <div
            className="lwrapper col-xs-12"
            style={{ visibility: this.props.scRemark ? "visible" : "hidden" }}
          >
            <div className="title title_margin">
              <div id="SCRemark" />
            </div>
          </div> */}

          <div className="sc-title-bg sc-title">
            {this.getText(this.props.sys_function, "title")}
          </div>
{/* 
          <div className="lwrapper col-12">
            <div className="title">
              {this.props.sys_function !== "IVR_PARTIAL"
                ? strings.title_input_fivr_Cage
                : strings.title_input_fivr}
            </div>
          </div> */}

          <div className="form-group row col-12 inputDivSun">
            <table className="col-4 sunTable">
              <tbody>
                <tr>
                  <th>{strings.title_input_fivr}</th>
                </tr>
              </tbody>
            </table>
            <input
              className="col-8 inputClass"
              id="ivrpwd"
              name="ivrpwd"
              onFocus={this.handleFocus}
              onChange={this.props.fieldChange}
              placeholder={strings.title_input_fivr}
              type="password"
              minLength="6"
              maxLength="10"
              pattern="[0-9]*"
              autoComplete="off"
            />
          </div>

          <div className="form-group row col-12 valDivSun">
            <div className="col-4" />
            <div className="col-7 valClass">
              {}
            </div>
          </div>

          <div className="form-group row col-12 inputDivSun">
            <table className="col-4 sunTable">
              <tbody>
                <tr>
                  <th>{strings.subtitle1}</th>
                </tr>
              </tbody>
            </table>
            <input
              className="col-8 inputClass"
              id="wOneTimePassword"
              name="wOneTimePassword"
              onFocus={this.handleFocus}
              onChange={this.props.fieldChange}
              placeholder={strings.inputDynPW}
              type="password"
              pattern="[0-9]*"
              autoComplete="off"
            />
          </div>

          <div className="form-group row col-12 valDiv ">
            <div className="col-4" />
            <div className="col-7 valClass ">
              <span id="valText" className="remark">
                {this.props.convertExpiredTime}
                <br />
                {strings.msg}
                {/* should not be requestID, need to get sms No from API */}
                {trimReqID(this.props.requestId)}
              </span>
            </div>
          </div>

          <div className="wrapper col-*">
            <input
              autoComplete="off"
              type="button"
              className="col-12 myButtonStyle"
              style={{ marginTop: "0px" }}
              id="pwbutton"
              disabled={this.props.expireTimeCounter > 0}
              value={this.props.resetButtonContent}
              onClick={this.props.resetOTP}
            />
          </div>

          <div className="wrapper col-*">
            <input
              type="submit"
              value={strings.confirm}
              className="myButtonStyle"
              id="SunButton"
              disabled={this.props.isDisableSubmit}
            />
          </div>
          <div className="clearfix" />
        </form>

        {this.props.showAlertFlag && (
          <AlertConfirm
            onClickConfirm={this.props.hideAlert}
            header={this.props.msgheader}
            body={this.props.msg}
          />
        )}

        {this.props.verifyResult.processState === 1 && <Loading />}
      </div>
    );
  }
}

FIVR_OTP.propTypes = {
  requestId: PropTypes.string.isRequired,
  verifyDigits: PropTypes.string.isRequired,
  langCode: PropTypes.oneOf([
    "zh-TW",
    "zh-CN",
    "en-US",
    "ja-JP",
    "ko-KR",
    "th-TH"
  ]).isRequired,
  verifyResult: PropTypes.object.isRequired,
  sys_source: PropTypes.oneOf(["SUN"]).isRequired,
  convertExpiredTime: PropTypes.string.isRequired,
  fieldChange: PropTypes.func.isRequired,
  isDisableSubmit: PropTypes.bool.isRequired,
  handleSubmit: PropTypes.func.isRequired,

  msgheader: PropTypes.string.isRequired,
  msg: PropTypes.string.isRequired,
  showAlert: PropTypes.func.isRequired,
  hideAlert: PropTypes.func.isRequired,
  showAlertFlag: PropTypes.bool.isRequired,
  history: PropTypes.object.isRequired
};

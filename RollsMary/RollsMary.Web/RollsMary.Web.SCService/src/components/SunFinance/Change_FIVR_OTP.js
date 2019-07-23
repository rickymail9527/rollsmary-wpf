import React, { Component } from "react";
import PropTypes from "prop-types";
import strings from "../../constants/lang";
import AlertConfirm from "../AlertConfirm/AlertConfirm";
import convertToWords from "../../utils/convertNumToWords";
import Loading from "../Loading";
import trimReqID from "../../utils/trimReqID";
import { rtnMsgTitle, rtnMsg } from "../../utils/apiUtils"

export default class Change_FIVR_OTP extends Component {
  componentDidUpdate(prevProps, prevState) {
    // if (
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

  getPlaceholder = index => {
    switch (index) {
      case "a":
        // new PW
        // remove trailing colon(:) for this case
        return (strings.pleaseinput + strings.NewPW).slice(0, -1);
      case "b":
        return strings.InsertPWAgian;
      case "c":
        return strings.insertDynPWFromSMS;
      default:
        return "";
    }
  };

  getText = (sys_function, textType) => {
    switch (sys_function) {
      case "IVR_CHANGE":
        if (textType === "title") {
          // TODO: to be amended later
          return this.props.agentCName && this.props.agentCode ? (
            <span>{`${this.props.agentCode} | ${this.props.agentCName}`}</span>
          ) : (
            ""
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
  
          <div className="form-group row col-12 inputDivSun">
            <table className="col-4 sunTable">
              <tbody>
                <tr>
                  <th className="pw-left">{strings.oldpw}</th>
                </tr>
              </tbody>
            </table>
            <input
              className="col-8 inputClass"
              id="ivrpwd"
              name="ivrpwd"
              onFocus={this.handleFocus}
              onChange={this.props.fieldChange}
              placeholder={strings.pleaseinput + strings.oldpw}
              type="password"
              maxLength="10"
              minLength="6"
              pattern="[0-9]*"
              autoComplete="off"
            />
          </div>
         
          <div className="form-group row col-12 valDivSun">
            <div className="col-4" />
            <div className="col-7 valClass">
              {/* @Html.ValidationMessage("ivrPassword4", new { @class = "" }) */}
            </div>
          </div>

          <div className="form-group row col-12 inputDivSun">
            <table className="col-4 sunTable">
              <tbody>
                <tr>
                  <th className="pw-left">{strings.NewPW}</th>
                </tr>
              </tbody>
            </table>
            <input
              className="col-8 inputClass"
              id="NewPW"
              name="NewPW"
              onFocus={this.handleFocus}
              onChange={this.props.fieldChange}
              placeholder={this.getPlaceholder("a")}
              type="password"
              maxLength="10"
              pattern="[0-9]*"
              autoComplete="off"
            />
          </div>

          <div className="form-group row col-12 valDivSun">
            <div className="col-4" />
            <div className="col-7 valClass" />
          </div>

          <div className="form-group row col-12 inputDivSun">
            <table className="col-4 sunTable">
              <tbody>
                <tr>
                  <th className="pw-left">{strings.ConfirmNewPW}</th>
                </tr>
              </tbody>
            </table>
            <input
              className="col-8 inputClass"
              id="ConfirmNewPW"
              name="ConfirmNewPW"
              onFocus={this.handleFocus}
              onChange={this.props.fieldChange}
              placeholder={this.getPlaceholder("b")}
              type="password"
              maxLength="10"
              pattern="[0-9]*"
              autoComplete="off"
            />
          </div>

          <div className="form-group row col-12 valDivSun">
            <div className="col-4" />
            <div className="col-7 valClass" />
          </div>

          <div className="form-group row col-12 inputDivSun">
            <table className="col-4 sunTable">
              <tbody>
                <tr>
                  <th className="pw-left">{strings.subtitle1}</th>
                </tr>
              </tbody>
            </table>
            <input
              className="col-8 inputClass"
              id="wOneTimePassword"
              name="wOneTimePassword"
              onFocus={this.handleFocus}
              onChange={this.props.fieldChange}
              placeholder={this.getPlaceholder("c")}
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
              value={strings.confirmChange}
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

Change_FIVR_OTP.propTypes = {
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

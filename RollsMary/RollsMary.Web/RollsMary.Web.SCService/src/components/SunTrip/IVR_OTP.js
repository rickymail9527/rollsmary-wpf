import React, { Component } from "react";
import PropTypes from "prop-types";
import "../../scss/SunTrip.css";
import strings from "../../constants/lang";
import AlertConfirm from "../AlertConfirm/AlertConfirm";
import convertToWords from "../../utils/convertNumToWords";
import Loading from "../../components/Loading";
import trimReqID from "../../utils/trimReqID";
import tickIcon from "../../images/tickIcon.png";
import tickGrey from "../../images/tickGrey.png";

export default class IVR_OTP extends Component {
  componentDidUpdate(prevProps, prevState) {
    if (
      this.props.verifyResult.processState === 2 &&
      this.props.verifyResult.response.wSuccess
    ) {
      // this.props.history.push(this.props.successurl);
      this.props.showAlert("", strings.success);
    }

    if (
      prevProps.verifyResult !== this.props.verifyResult &&
      this.props.verifyResult.processState === 3
    ) {
      this.props.showAlert(this.getAlertMsgTitle(), this.getAlertMsgBody());
    }
  }

  /*Covert verify digit field name according to lang_code */
  getDigit = number => {
    let digits = this.props.verifyDigits.split("-");
    if (digits.length < 4) {
      return "";
    } else {
      switch (this.props.langCode) {
        case "zh-TW":
          return (
            "第" + convertToWords(digits[number], this.props.langCode) + "個位:"
          );
        case "zh-CN":
          return (
            "第" + convertToWords(digits[number], this.props.langCode) + "个位:"
          );
        case "en-US":
          if (digits[number] === "1") {
            return digits[number] + "st digit:";
          } else if (digits[number] === "2") {
            return digits[number] + "nd digit:";
          } else if (digits[number] === "3") {
            return digits[number] + "rd digit:";
          } else {
            return digits[number] + "th digit:";
          }
        case "ja_JP":
          return (
            "第" +
            convertToWords(digits[number], this.props.langCode) +
            "ケタ目:"
          );
        case "ko-KR":
          return (
            "第" +
            convertToWords(digits[number], this.props.langCode) +
            "번째 자리:"
          );
        case "th-TH":
          return (
            "หลักที่ " +
            convertToWords(digits[number], this.props.langCode) +
            ":"
          );
        default:
          return (
            "第" + convertToWords(digits[number], this.props.langCode) + "個位:"
          );
      }
    }
  };

  getPlaceholder = num => {
    let placeholder = strings.subtitle + this.getDigit(num);
    return placeholder.slice(0, -1);
  };

  handleFocus = e => {
    e.target.select();
  };

  getAlertMsgTitle = () => {
    switch (this.props.verifyResult.error.wMsgNo) {
      case "10000026":
      case "10005002":
      case "10000027":
      case "10005003":
      case "10016011":
        return strings.av_title;
      default:
        return "";
    }
  };

  getAlertMsgBody = () => {
    if (strings[this.props.verifyResult.error.wMsgNo] === undefined) {
      return strings.av_title + " " + this.props.verifyResult.error.wMsgNo;
    } else {
      return strings[this.props.verifyResult.error.wMsgNo];
    }
  };

  getText = (sys_function, textType) => {
    switch (sys_function) {
      case "SETAUTH":
        if (textType === "title") {
          // TODO: to be amended later
          return (
            <div>
              <span className="custom-span">{strings.agent}</span> <br />
              <b>{`${this.props.agentCode} | ${this.props.agentCName}`}</b>
              <br />
              {this.props.phone_no && this.props.dial_code
                ? `+${this.props.dial_code} ${this.props.phone_no}`
                : "+853 6666 8839"}
            </div>
          );
        }
        break;
      // TODO: SET
      case "SET_AUTH_ACCESS":
      case "SET_AGENT_AUTH":
        if (textType === "title") {
          return <div className="sc-title-suntrip">{strings.veriPW_title}</div>;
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
          <div className="lwrapper col-12">
            <div className="title">
              {this.props.sys_function === "SETAUTH"
                ? strings.subtitle
                : strings.cage_subtitle}
            </div>
          </div>

          <div className="form-group row col-12 inputDivSun">
            <table className="col-4 sunTable">
              <tbody>
                <tr>
                  <th>{this.getDigit(0)}</th>
                </tr>
              </tbody>
            </table>
            <input
              className="col-8 inputClass"
              id="ivrPassword1"
              name="ivrPassword1"
              onFocus={this.handleFocus}
              onChange={this.props.fieldChange}
              placeholder={this.getPlaceholder(0)}
              type="password"
              maxLength="1"
              pattern="[0-9]*"
              autoComplete="off"
            />
          </div>

          <div className="form-group row col-12 valDivSun">
            <div className="col-4" />
            <div className="col-7 valClass">
              {/* @Html.ValidationMessage("ivrPassword1", new { @class = "" }) */}
            </div>
          </div>

          <div className="form-group row col-12 inputDivSun">
            <table className="col-4 sunTable">
              <tbody>
                <tr>
                  <th>{this.getDigit(1)}</th>
                </tr>
              </tbody>
            </table>
            <input
              className="col-8 inputClass"
              id="ivrPassword2"
              name="ivrPassword2"
              onFocus={this.handleFocus}
              onChange={this.props.fieldChange}
              placeholder={this.getPlaceholder(1)}
              type="password"
              maxLength="1"
              pattern="[0-9]*"
              autoComplete="off"
            />
          </div>

          <div className="form-group row col-12 valDivSun">
            <div className="col-4" />
            <div className="col-7 valClass">
              {/* @Html.ValidationMessage("ivrPassword2", new { @class = "" }) */}
            </div>
          </div>

          <div className="form-group row col-12 inputDivSun">
            <table className="col-4 sunTable">
              <tbody>
                <tr>
                  <th> {this.getDigit(2)}</th>
                </tr>
              </tbody>
            </table>
            <input
              className="col-8 inputClass"
              id="ivrPassword3"
              name="ivrPassword3"
              onFocus={this.handleFocus}
              onChange={this.props.fieldChange}
              placeholder={this.getPlaceholder(2)}
              type="password"
              maxLength="1"
              pattern="[0-9]*"
              autoComplete="off"
            />
          </div>

          <div className="form-group row col-12 valDivSun">
            <div className="col-4" />
            <div className="col-7 valClass">
              {/* @Html.ValidationMessage("ivrPassword3", new { @class = "" }) */}
            </div>
          </div>

          <div className="form-group row col-12 inputDivSun">
            <table className="col-4 sunTable">
              <tbody>
                <tr>
                  <th>{this.getDigit(3)}</th>
                </tr>
              </tbody>
            </table>
            <input
              className="col-8 inputClass"
              id="ivrPassword4"
              name="ivrPassword4"
              onFocus={this.handleFocus}
              onChange={this.props.fieldChange}
              placeholder={this.getPlaceholder(3)}
              type="password"
              maxLength="1"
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
                  <th>
                    {this.props.sys_function === "SETAUTH"
                      ? strings.activationCode
                      : strings.subtitle1}
                  </th>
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

          {this.props.sys_function !== "SETAUTH" && (
            <React.Fragment>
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

              <div className="wrapper col-12">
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
            </React.Fragment>
          )}

          <div className="wrapper col-12">
            {this.props.sys_function === "SETAUTH" ? (
              <input
                type="submit"
                value={strings.confirm}
                className="myButtonStyle sun-btn"
                id="SunButton"
                disabled={this.props.isDisableSubmit}
              />
            ) : (
              <button
                type="submit"
                className={
                  this.props.isDisableSubmit
                    ? "myButtonStyle btn-disabled confirm-marg"
                    : "myButtonStyle confirm-marg"
                }
                id="SunButton"
                disabled={this.props.isDisableSubmit}
              >
                {this.props.isDisableSubmit ? (
                  <img src={tickGrey} className="tick-grey" alt="tickIcon" />
                ) : (
                  <img src={tickIcon} className="tick" alt="tickIcon" />
                )}

                {strings.confirm2}
              </button>
            )}
            {/* <input
              type="submit"
              value={`   ${strings.confirm}`}
              className="myButtonStyle"
              id="SunButton"
              disabled={this.props.isDisableSubmit}
            />*/}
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

IVR_OTP.propTypes = {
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
  sys_source: PropTypes.oneOf(["SUN", "SUNTRIP", "TG"]).isRequired,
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

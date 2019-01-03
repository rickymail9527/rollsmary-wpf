import React, { Component } from "react";
import PropTypes from "prop-types";
import strings from "../../constants/lang";
import AlertConfirm from "../AlertConfirm/AlertConfirm";

export default class RESET_FIVR_OTP extends Component {

  componentDidUpdate(prevProps, prevState) {
    if (
      this.props.verifyResult.processState === 2 &&
      this.props.verifyResult.response.wSuccess
    ) {
      this.props.history.push(this.props.successurl);
    }

    if (
      prevProps.verifyResult !== this.props.verifyResult &&
      this.props.verifyResult.processState === 3
    ) {
      this.props.showAlert();
    }
  }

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

  render() {
    strings.setLanguage(this.props.langCode);

    return (
      <React.Fragment>
        <form noValidate onSubmit={this.props.handleSubmit}>
          {/* <div
            className="lwrapper col-xs-12"
            style={{ visibility: this.props.scRemark ? "visible" : "hidden" }}
          >
            <div className="title title_margin">
              <div id="SCRemark" />
            </div>
          </div> */}


          <div className="lwrapper col-12">
            <div className="title">{strings.subtitle}</div>
          </div>

          <div className="form-group row col-12 inputDivSun">
            <table className="col-4 sunTable">
              <tbody>
                <tr>
                  <th>{strings.NewPW}</th>
                </tr>
              </tbody>
            </table>
            <input
              className="col-8 inputClass"
              id="NewPW"
              name="NewPW"
              onFocus={this.handleFocus}
              onChange={this.props.fieldChange}
              type="password"
              maxLength="10"
              pattern="[0-9]*"
              autoComplete="off"
            />
          </div>

          <div className="form-group row col-12 valDivSun">
            <div className="col-4" />
            <div className="col-7 valClass">
            </div>
          </div>

          <div className="form-group row col-12 inputDivSun">
            <table className="col-4 sunTable">
              <tbody>
                <tr>
                  <th>{strings.ConfirmNewPW}</th>
                </tr>
              </tbody>
            </table>
            <input
              className="col-8 inputClass"
              id="ConfirmNewPW"
              name="ConfirmNewPW"
              onFocus={this.handleFocus}
              onChange={this.props.fieldChange}
              type="password"
              maxLength="10"
              pattern="[0-9]*"
              autoComplete="off"
            />
          </div>

          <div className="form-group row col-12 valDivSun">
            <div className="col-4" />
            <div className="col-7 valClass">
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
                {this.props.requestId}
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
          
          <div className="wrapper col-12">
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
            header={this.getAlertMsgTitle()}
            body={this.getAlertMsgBody()}
          />
        )}
      </React.Fragment>
    );
  }
}

RESET_FIVR_OTP.propTypes = {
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
  hideAlert:PropTypes.func.isRequired,
  showAlert:PropTypes.func.isRequired,
  showAlertFlag:PropTypes.bool.isRequired,
  history:PropTypes.object.isRequired
};

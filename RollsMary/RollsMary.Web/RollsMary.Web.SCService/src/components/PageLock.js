import React, { Component } from "react";
import PropTypes from "prop-types";
import strings from "../constants/lang";
import AlertConfirm from "./AlertConfirm/AlertConfirm";

export default class PageLock extends Component {
  render() {
    strings.setLanguage(this.props.langCode);

    return (
      <React.Fragment>        
        {this.props.showAlertFlag && (
          <AlertConfirm
            onClickConfirm={this.props.hideAlert}
            header={this.props.msgheader}
            body={this.props.msg}
          />
        )}
      </React.Fragment>
    );
  }
}

PageLock.propTypes = {  
  langCode: PropTypes.oneOf([
  "zh-TW",
  "zh-CN",
  "en-US",
  "ja-JP",
  "ko-KR",
  "th-TH"
]).isRequired,
  msgheader:PropTypes.string.isRequired,
  msg:PropTypes.string.isRequired,
  showAlert:PropTypes.func.isRequired,
  hideAlert:PropTypes.func.isRequired,
  showAlertFlag:PropTypes.bool.isRequired,
};

import React, { Component } from "react";
import "../../scss/alert-confirm.css";
import strings from "../../constants/lang";

export default class AlertConfirm extends Component {
  constructor(props) {
    super(props);
    this.state = {
      isHiddenCancel: true
    };
  }

  render() {
    return (
      <div className="ms-alert">
        <div className="ms-alert-body">
          <div className="ms-alert-header" />
          {this.props.header}
          <div className="ms-alert-content">{this.props.body}</div>
          <div className="ms-alert-buttons">
            <div
              className="ms-alert-button confirm"
              onClick={this.props.onClickConfirm}
            >
              {strings.confirm2}
            </div>
            {!this.state.isHiddenCancel && (
              <div className="ms-alert-button cancel" />
            )}
          </div>
        </div>
      </div>
    );
  }
}

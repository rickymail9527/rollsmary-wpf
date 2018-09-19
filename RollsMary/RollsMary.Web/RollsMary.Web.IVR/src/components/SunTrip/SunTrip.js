import React, { Component } from "react";
import { Button, Input, Form } from "reactstrap";
class SunTrip extends Component {

  constructor(props) {
    super(props);

    this.state = { IVRPwd: ""};
  }


  handleSubmit = e => {
    e.preventDefault();

    const {
      IVRPwd
    } = this.state;

    let postVerifyDataParams = {
      ivrPasswordFull: IVRPwd,
      sys_source: this.props.sys_source,
      requestId: this.props.requestId
    };
    this.props.submitData(postVerifyDataParams);
  };
  
  updateState = e => {
    let value = e.target.value;
    this.setState({ [e.target.name]: value });
  };

  render() {
    return (
      <Form className="mx-2 h-100 Container" onSubmit={this.handleSubmit}>
          <p className="Content-string">
            你正在消費 <span style={{ color: "#C30000" }}>HKD {this.props.expense}</span> ,<br />
            確認無誤後，請輸入交易認証密碼
          </p>

          <Input
            type="password"
            name="IVRPwd"
            id="IVR"
            placeholder="請輸入"
            className="input center"
            style={{ border: "1px solid rgb(193,184,164)", lineHeight: "15vw" }}
            onChange={this.updateState}
          />

          <Button
            color="primary"
            className="margin-confirm-button"
            size="lg"
            block
            style={{ letterSpacing: "15px" }}
          >
            確定
          </Button>
      </Form>
    );
  }
}

export default SunTrip;

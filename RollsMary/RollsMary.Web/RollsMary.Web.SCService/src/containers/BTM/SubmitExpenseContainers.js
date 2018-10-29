import React, { Component } from "react";
import queryString from "query-string";
import Loading from "../../components/Loading";
import "../../scss/BTM.css";

import SubmitExpense from "../../components/BTM/SubmitExpense";
import PaymentProcess from "../../components/BTM/PaymentProcess";

import { GetBTMRequest,SetValue } from "../../actions/BTMServices";
import { PostVerify } from "../../actions/PostVerifyServices";

import { connect } from "react-redux";

//import { Alert } from 'react-alert'


export class SubmitExpenseContainers extends Component {

  constructor( props ) {
    super( props );

    this.getData = this.getData.bind(this);
    this.handleSubmit = this.handleSubmit.bind(this);
    this.handleCancel = this.handleCancel.bind(this);
    this.handleInputChange = this.handleInputChange.bind(this);
    this.checkprocessstate = this.checkprocessstate.bind(this);
  }

  // checkRedirect = () => {
  //   if (this.props.verifyResult.response.wSuccess === "True") {
  //     return <Redirect to="/success" />;
  //   } else {
  //     return <Redirect to="/fail" />;
  //   }
  // };

  checkprocessstate () {
    const {style}=queryString.parse(this.props.location.search);

    if(this.props.SubmitExpenseStore.error != null){
      return(
        <PaymentProcess style={style} status={3} onCancel={this.handleCancel}/>
      )
    }else{
      switch (this.props.PostVerifyStore.processState)
      {
        case 1: 
        case 2:
        case 3:
          return(
            <PaymentProcess style={style} status={this.props.PostVerifyStore.processState} onCancel={this.handleCancel}/>
            ) 
        default:
        if(this.props.SubmitExpenseStore.amount){
            
            return (
              <SubmitExpense 
              onChange={this.handleInputChange}  
              currency={this.props.SubmitExpenseStore.currency}
              amount={this.props.SubmitExpenseStore.amount} 
              ivrpwd={this.props.SubmitExpenseStore.ivrpwd} 
              onSubmit={this.handleSubmit}
              onCancel={this.handleCancel}
              style={style}
              />)        
          }else{
            return (
              <Loading/>
            )
          }      
      }
    }
  }
  
  componentWillMount() {
    this.getData();
  }

  getData() {
    const params = queryString.parse(this.props.location.search);
    let p = {
      requestID: params.requestId,
      token: params.token,
      style: params.style
    };

    if (p.token !== '' && p.requestID !== '') {
      this.props.GetBTMRequest(p);
    }
  }

  handleInputChange(field,value){
    this.props.SetValue(field,value);
  }

  handleSubmit(){
    let params = {
      token : this.props.SubmitExpenseStore.token,
      requestid : this.props.SubmitExpenseStore.requestID,
      ivrpwd : this.props.SubmitExpenseStore.ivrpwd,
      sys_source : 'BTM'
    }
    this.props.PostVerify(params);
  }

  handleCancel(){
    //Cancel then call sunapps api 
    switch (this.props.SubmitExpenseStore.style){
      case 'BTM':
        console.log('BTM');
        break;
      case 'SunFinancial':
        console.log('SunFinancial');
        break;
      default:     
        break;
    }
  }

  render() {

    return (
      <React.Fragment>
        { <this.checkprocessstate />}
      </React.Fragment>
    );
  }

}


function mapStateToProps(state) {
  const SubmitExpenseStore = state.SubmitExpenseStore;
  const PostVerifyStore = state.PostVerifyStore;
  return {
    SubmitExpenseStore,
    PostVerifyStore
  };
}

function mapDispatchToProps(dispatch) {
  return {
    GetBTMRequest: params => {
      dispatch(GetBTMRequest(params));
    },
    SetValue: (filed, value) =>{
      dispatch(SetValue(filed, value));
    },
    PostVerify: params =>{
      dispatch(PostVerify(params));
    }

  };
}

export default connect(
  mapStateToProps,
  mapDispatchToProps
)(SubmitExpenseContainers);


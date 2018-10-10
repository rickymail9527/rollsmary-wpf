import React, { Component } from 'react';
import icon from "./images/icnMembershipCardBrown.png";

export default class Header extends Component {    
    render(){
        return <header className="App-header">
            <img src={icon} alt="logo" />
          </header>;
    }
}

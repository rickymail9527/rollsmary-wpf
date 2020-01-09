import jwt_decode from 'jwt-decode';

export class Utils {

    static getHost() {
        return window.location.hostname;
    }

    static getUserIP( onNewIP ) {
        //  onNewIp - your listener function for new IPs
        //compatibility for firefox and chrome
        var myPeerConnection = window.RTCPeerConnection || window.mozRTCPeerConnection || window.webkitRTCPeerConnection;
        var pc = new myPeerConnection({
            iceServers: []
        }),
        noop = function() {},
        localIPs = {},
        ipRegex = /([0-9]{1,3}(\.[0-9]{1,3}){3}|[a-f0-9]{1,4}(:[a-f0-9]{1,4}){7})/g,
        key;

        function iterateIP(ip) {
            if (!localIPs[ip]) onNewIP(ip);
            localIPs[ip] = true;
        }

         //create a bogus data channel
        pc.createDataChannel("");

        // create offer and set local description
        pc.createOffer().then(function(sdp) {
            sdp.sdp.split('\n').forEach(function(line) {
                if (line.indexOf('candidate') < 0) return;
                line.match(ipRegex).forEach(iterateIP);
            });

            pc.setLocalDescription(sdp, noop, noop);
        }).catch(function(reason) {
            // An error occurred, so handle the failure to connect
        });

        //listen for candidate events
        pc.onicecandidate = function(ice) {
            if (!ice || !ice.candidate || !ice.candidate.candidate || !ice.candidate.candidate.match(ipRegex)) return;
            ice.candidate.candidate.match(ipRegex).forEach(iterateIP);
        };
    }

    static checkStatus( response ) {
        if ( !response.ok ) {
            const error = new Error( response.statusText );
            error.response = response;
            throw error;
        }
        return response;
    }

    static getResponseText( response ) {
        return response.text();
    }

    static parseJSON( response ) {
        return response.json();
    }

    static parseJWT( json ) {
        let obj = jwt_decode( json, '', true );
        return {
            identity: obj,
            jwt: json
        };
    }

    static getParameterByName(name, url) {
        if (!url) url = window.location.href;
        name = name.replace(/[\[\]]/g, '\\$&');
        var regex = new RegExp('[?&]' + name + '(=([^&#]*)|&|#|$)'),
            results = regex.exec(url);
        if (!results) return null;
        if (!results[2]) return '';
        return decodeURIComponent(results[2].replace(/\+/g, ' '));
    }

    static HKDnumber( number ) {
        var num = number + "";
        num = num.replace(new RegExp(",","g"),"");
        // 正负号处理
        var symble = "";
        if(/^([-+]).*$/.test(num)) {
            symble = num.replace(/^([-+]).*$/,"$1");
            num = num.replace(/^([-+])(.*)$/,"$2");
        }
        if(/^[0-9]+(\.[0-9]+)?$/.test(num)) {
            num = num.replace(new RegExp("^[0]+","g"),"");
            if(/^\./.test(num) || num === '') {
                num = "0" + num;
            }
            
            var decimal = num.replace(/^[0-9]+(\.[0-9]+)?$/,"$1");
            var integer= num.replace(/^([0-9]+)(\.[0-9]+)?$/,"$1");
            var re=/(\d+)(\d{3})/;
            while(re.test(integer)){
                integer = integer.replace(re,"$1,$2");
            }
            return symble + integer + decimal;
        } else {
            return number;
        } 
    }

    static JoinAgentCodeOld(agentDisplay) {
        var _t = agentDisplay.split(' ');
        if(_t.length > 2) _t.splice(1, 1);

        return _t.join('').replace('(', '').replace(')','');
    }
}
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Web;

namespace CarRental.Helpers {
    public class Shared {
        private static LoginInfo __loginInfo;
        public static LoginInfo LoginInfo {
            get {
                if (__loginInfo == null) __loginInfo = new LoginInfo();
                return __loginInfo;
            }
            set {
                __loginInfo = value;
            }
        }
    }

    public class LoginInfo {
        public string wUserId { get; set; }
        public string wUserType { get; set; }
        public bool wAuthorized { get; set; }
    }
}
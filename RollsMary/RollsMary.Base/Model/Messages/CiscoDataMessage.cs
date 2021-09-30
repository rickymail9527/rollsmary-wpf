using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {

    public class CiscoDataMessage : MessageBase {
        private bool __isHandled = false;
        //Default is Caller Display that is call in
        private ENUM_CISCO_TYPE __ciscoType = ENUM_CISCO_TYPE.CALL_IN;
        private bool __isChangingAgent = false;

        public string Guid { get; set; }
        public string CountryCode { get; set; }
        public string TelNo { get; set; }
        public ENUM_CISCO_TYPE CiscoType { get { return __ciscoType; } set { __ciscoType = value; } }
        public bool IsChangingAgent { get { return __isChangingAgent; } set { __isChangingAgent = value; } }
        public bool IsHandled { get { return __isHandled; } set { __isHandled = value; } }
    }

    public enum ENUM_CISCO_TYPE {
        CALL_IN = 0,
        CALL_OUT
    }
}
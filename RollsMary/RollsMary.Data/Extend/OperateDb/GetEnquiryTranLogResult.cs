using System.Runtime.Serialization;


namespace RollsMary.Data.DataContext.OperateDbContext {
    public partial class GetEnquiryTranLogResult {
        //wCompCName,wDataCName,wUpdCName,wAgentCode,wAgentCode_Display,wLineGrp,wAuthByCName

        private string _wCompCName;
        [DataMember]
        public string wCompCName {
            get { return _wCompCName; }
            set { _wCompCName = value; }
        }

        private string _wDataCName;
        [DataMember]
        public string wDataCName {
            get { return _wDataCName; }
            set { _wDataCName = value; }
        }

        private string _wUpdCName;
        [DataMember]
        public string wUpdCName {
            get { return _wUpdCName; }
            set { _wUpdCName = value; }
        }

        private string _wAgentCode;
        [DataMember]
        public string wAgentCode {
            get { return _wAgentCode; }
            set { _wAgentCode = value; }
        }

        private string _wAgentCode_Display;
        [DataMember]
        public string wAgentCode_Display {
            get { return _wAgentCode_Display; }
            set { _wAgentCode_Display = value; }
        }

     
        private string _wAuthByCName;
        [DataMember]
        public string wAuthByCName {
            get { return _wAuthByCName; }
            set { _wAuthByCName = value; }
        }

    }
}

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OperateDbContext {
    public partial class GetOperateTranDtlResult {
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

        private string _wAgentCName;
        [DataMember]
        public string wAgentCName {
            get { return _wAgentCName; }
            set { _wAgentCName = value; }
        }

        private string _wIntroducerAgentCName;
        [DataMember]
        public string wIntroducerAgentCName {
            get { return _wIntroducerAgentCName; }
            set { _wIntroducerAgentCName = value; }
        }

        private string _wIntroducerAgentCode_Display;
        [DataMember]
        public string wIntroducerAgentCode_Display {
            get { return _wIntroducerAgentCode_Display; }
            set { _wIntroducerAgentCode_Display = value; }
        }

        private string _wUpdCName { get; set; }
        [DataMember]
        public string wUpdCName {
            get { return _wUpdCName; }
            set { _wUpdCName = value; }
        }

        private string _wUpdEName;
        [DataMember]
        public string wUpdEName {
            get { return _wUpdEName; }
            set { _wUpdEName = value; }
        }

        private string _wStartByCName;
        [DataMember]
        public string wStartByCName {
            get { return _wStartByCName; }
            set { _wStartByCName = value; }
        }

        private string _wEndByCName;
        [DataMember]
        public string wEndByCName {
            get { return _wEndByCName; }
            set { _wEndByCName = value; }
        }

        private string _wLastSeqCustCurrencyCName;
        [DataMember]
        public string wLastSeqCustCurrencyCName {
            get { return _wLastSeqCustCurrencyCName; }
            set { _wLastSeqCustCurrencyCName = value; }
        }

        private string _wLastSeqCapitalCurrencyCName;
        [DataMember]
        public string wLastSeqCapitalCurrencyCName {
            get { return _wLastSeqCapitalCurrencyCName; }
            set { _wLastSeqCapitalCurrencyCName = value; }
        }

        //R#32100 轉mCustomer table到RollsMary_Operate @2017-5-24
        //private string _wCustCName;
        //[DataMember]
        //public string wCustCName {
        //    get { return _wCustCName; }
        //    set { _wCustCName = value; }
        //}

        private short _wHaveStaff;
        [DataMember]
        public short wHaveStaff {
            get { return _wHaveStaff; }
            set { _wHaveStaff = value; }
        }

        private List<long> _wSpecialIOUTranRefNoList;
        [DataMember]
        public List<long> wSpecialIOUTranRefNoList {
            get { return _wSpecialIOUTranRefNoList; }
            set { _wSpecialIOUTranRefNoList = value; }
        }

        private string _wFollowByCName;
        [DataMember]
        public string wFollowByCName {
            get { return _wFollowByCName; }
            set { _wFollowByCName = value; }
        }
    }
}

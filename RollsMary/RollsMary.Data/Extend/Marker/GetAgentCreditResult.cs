using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.MarkerContext {

    public partial class GetAgentCreditResult {
        private decimal _wCreditAmtOrg;

        [DataMember]
        public decimal wCreditAmtOrg {
            get { return _wCreditAmtOrg; }
            set { _wCreditAmtOrg = value; }
        }

        private decimal _wCreditCapitalAmtOrg;

        [DataMember]
        public decimal wCreditCapitalAmtOrg {
            get { return _wCreditCapitalAmtOrg; }
            set { _wCreditCapitalAmtOrg = value; }
        }

        private decimal _wCapitalAmtOrg;

        [DataMember]
        public decimal wCapitalAmtOrg {
            get { return _wCapitalAmtOrg; }
            set { _wCapitalAmtOrg = value; }
        }

        private decimal _wMthInterestAmtOrg;

        [DataMember]
        public decimal wMthInterestAmtOrg {
            get { return _wMthInterestAmtOrg; }
            set { _wMthInterestAmtOrg = value; }
        }

        private decimal _wCreditAmtYellowOrg;

        [DataMember]
        public decimal wCreditAmtYellowOrg {
            get { return _wCreditAmtYellowOrg; }
            set { _wCreditAmtYellowOrg = value; }
        }

        private decimal _wCreditAmtForeignOrg;

        [DataMember]
        public decimal wCreditAmtForeignOrg {
            get { return _wCreditAmtForeignOrg; }
            set { _wCreditAmtForeignOrg = value; }
        }

        private decimal _wCashLoanAmtOrg;

        [DataMember]
        public decimal wCashLoanAmtOrg {
            get { return _wCashLoanAmtOrg; }
            set { _wCashLoanAmtOrg = value; }
        }

        private decimal _wMasterCasinoCreditAmtOrg;

        [DataMember]
        public decimal wMasterCasinoCreditAmtOrg {
            get { return _wMasterCasinoCreditAmtOrg; }
            set { _wMasterCasinoCreditAmtOrg = value; }
        }

        private decimal _wForeignCapitalAmtOrg;

        [DataMember]
        public decimal wForeignCapitalAmtOrg {
            get { return _wForeignCapitalAmtOrg; }
            set { _wForeignCapitalAmtOrg = value; }
        }

        private decimal _wExtGrpCreditAmtOrg;

        [DataMember]
        public decimal wExtGrpCreditAmtOrg {
            get { return _wExtGrpCreditAmtOrg; }
            set { _wExtGrpCreditAmtOrg = value; }
        }

        private decimal _wPokerCreditAmtOrg;

        [DataMember]
        public decimal wPokerCreditAmtOrg {
            get { return _wPokerCreditAmtOrg; }
            set { _wPokerCreditAmtOrg = value; }
        }


        private decimal _wPokerPropsCreditAmtOrg;
        [DataMember]
        public decimal wPokerPropsCreditAmtOrg {
            get { return _wPokerPropsCreditAmtOrg; }
            set { _wPokerPropsCreditAmtOrg = value; }
        }

        private bool _wIsPokerPropsUnlimit;
        [DataMember]
        public bool wIsPokerPropsUnlimit {
            get { return wPokerPropsUnlimit == 'Y' ? true : false; }
            set { _wIsPokerPropsUnlimit = value; }
        }



        private decimal? _wTotalAmt;

        [DataMember]
        public decimal? wTotalAmt {
            get { return (wCreditAmt + wCreditCapitalAmt + wCapitalAmt + wForeignCapitalAmt + wMasterCasinoCreditAmt + wMthInterestAmt); }
            set { _wTotalAmt = value; }
        }

        private long _wCreditAppRid = 0;

        [DataMember]
        public long wCreditAppRid {
            get { return _wCreditAppRid; }
            set { _wCreditAppRid = value; }
        }

        private string _wCreditAppDeptRemark;
        [DataMember]
        public string wCreditAppDeptRemark {
            get { return _wCreditAppDeptRemark; }
            set { _wCreditAppDeptRemark = value; }
        }
    }
}

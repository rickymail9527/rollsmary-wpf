using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.Extend.Report
{
    public partial class GetRptAccountingSummaryMonthAmt
    {
        private int _wCompNo;
        [DataMember]
        public int wCompNo
        {
            get
            {
                return _wCompNo;
            }

            set
            {
                _wCompNo = value;
            }
        }

        private string _wCompCName;
        [DataMember]
        public string WCompCName
        {
            get
            {
                return _wCompCName;
            }

            set
            {
                _wCompCName = value;
            }
        }

        private string _wIsForeign;
        [DataMember]
        public string wIsForeign
        {
            get
            {
                return _wIsForeign;
            }

            set
            {
                _wIsForeign = value;
            }
        }

        private string _wNumOfCustomers;
        [DataMember]
        public string wNumOfCustomers
        {
            get
            {
                return _wNumOfCustomers;
            }

            set
            {
                _wNumOfCustomers = value;
            }
        }

        private decimal _wWinLossAmt;
        [DataMember]
        public decimal wWinLossAmt
        {
            get
            {
                return _wWinLossAmt;
            }

            set
            {
                _wWinLossAmt = value;
            }
        }

        private decimal _wRollingAmt;
        [DataMember]
        public decimal wRollingAmt
        {
            get
            {
                return _wRollingAmt;
            }

            set
            {
                _wRollingAmt = value;
            }
        }

    
}
}

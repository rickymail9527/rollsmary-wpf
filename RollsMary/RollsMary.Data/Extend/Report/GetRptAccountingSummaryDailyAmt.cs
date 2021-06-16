using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.Extend.Report
{
    public partial class GetRptAccountingSummaryDailyAmt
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

        private DateTime _wDate;
        [DataMember]
        public DateTime wDate
        {
            get
            {
                return _wDate;
            }

            set
            {
                _wDate = value;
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

        private string _wIsDisplay;
        [DataMember]
        public string wIsDisplay
        {
            get
            {
                return _wIsDisplay;
            }

            set
            {
                _wIsDisplay = value;
            }
        }

    }
}

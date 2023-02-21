using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Operate.OperateDbService {
    public partial class OP_GetRollTranDtlByOperateTranDtlRIDResult {
        public string wAgentCode_Display {
            get { return wAgentCode_DisplayField; }
        }
        /*wDailyBal, wMthBal, wRollDateTime, wRemark, wCashAmt, wCapitalAmt, wIOUAmt,
	       wCashRatioAmt, wCapitalRatioAmt, wIOURatioAmt, wCIOURatioAmt*/
        public decimal wDailyBal {
            get { return wDailyBalField; }
        }

        public decimal wMthBal {
            get { return wMthBalField; }
        }

        public DateTime wRollDateTime {
            get { return wRollDateTimeField; }
        }
        public string wRemark {
            get { return wRemarkField; }
        }
        public decimal? wCashAmt {
            get { return wCashAmtField; }
        }
        public decimal? wCapitalAmt {
            get { return wCapitalAmtField; }
        }
        public decimal? wIOUAmt {
            get { return wIOUAmtField; }
        }
        public decimal? wCashRatioAmt {
            get { return wCashRatioAmtField; }
        }
        public decimal? wCapitalRatioAmt {
            get { return wCapitalRatioAmtField; }
        }

        public decimal? wIOURatioAmt {
            get { return wIOURatioAmtField; }
        }

        public decimal? wCIOURatioAmt {
            get { return wCIOURatioAmtField; }
        }
    }
}

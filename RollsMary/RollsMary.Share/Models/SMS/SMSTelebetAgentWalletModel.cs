using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Share.Models.SMS {
    public class SMSTelebetAgentWalletModel {
        public long RowID { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wLineGrpCompCName { get; set; }

        public string wAgentCode_Display { get; set; }

        public string wAgentCName { get; set; }

        public string wTranType { get; set; }

        public decimal wAmount { get; set; }

        public string wCurrCode { get; set; }

        public string wRemark { get; set; }

        public string wWalletBalStr { get; set; }

        public string wUpdByCName { get; set; }

        public string wUpdByUsrId { get; set; }

        public string wAuthByCName { get; set; }

        public string wAuthByUsrId { get; set; }

        public DateTime wUpdDt { get; set; }

        public decimal wRealAmount { get; set; }

        public string wWalletTotalBalStr { get; set; }

    }
}

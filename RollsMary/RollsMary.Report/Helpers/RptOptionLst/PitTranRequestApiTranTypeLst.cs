using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class PitTranRequestApiTranTypeLst : OptionLstBase {
        public PitTranRequestApiTranTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "", Title = Lang.txtAll });
                Options.Add(new Option() { Key = "PAYCOMM", Title = Lang.txtPayComm });
                Options.Add(new Option() { Key = "DEPOSIT", Title = Lang.txtDeposit });
                Options.Add(new Option() { Key = "WITHDRAWAL", Title = Lang.txtWithdrawal });
                Options.Add(new Option() { Key = "TRANSFER", Title = Lang.txtTransfer });
                Options.Add(new Option() { Key = "CASHCHECKIN", Title = Lang.txtPokerRollFundIn });
                Options.Add(new Option() { Key = "MARKERCHECKIN", Title = Lang.txtMarkerCheckIn });


            }
        }

    }
}

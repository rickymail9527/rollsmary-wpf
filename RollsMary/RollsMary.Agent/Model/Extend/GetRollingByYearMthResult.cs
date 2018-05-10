using RollsMary.Share.Global;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Agent.AgentService {
    public partial class GetRollingByYearMthResult {
        public string wCompSettleCurrCode {
            get {
                string _enableSettleCurrCode = SysInfo.mSysTable.Where(x => x.wItemCode == "IS_NOT_ENABLE_RATE_TYPE_LOCATION" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "N";
                string[] _enableSettleCurrCodeList = string.IsNullOrEmpty(_enableSettleCurrCode) ? new string[] { } : _enableSettleCurrCode.Split(',');
                List<int> _enableSettleCurrCodeCompNoList = new List<int>();
                foreach (UcCompanyModel c in SysInfo.UcCompany) {
                    if (!_enableSettleCurrCodeList.Any(x => x == c.wLocation)) {
                        _enableSettleCurrCodeCompNoList.Add(c.wCompNo);
                    }
                }
                bool IsEnableSettleCurrCode = _enableSettleCurrCodeCompNoList.Any(x => x == this.wCompNo);

                if (IsEnableSettleCurrCode)
                    return this.wCompCName + " " + Lang.txtSettleCurrCode + "  " + wCurrCodeCName + "  ";
                else {
                    return this.wCompCName;
                }
            }
        }

        public string wCurrCodeCName {
            get {
                string _cname = string.Empty;

                if (CurrCodeLst.Options.Any(x => x.Key == this.wSettleCurrCode)) {
                    _cname = CurrCodeLst.Options.Where(x => x.Key == this.wSettleCurrCode).FirstOrDefault().Title;
                }

                return _cname;
            }
        }
    }
}

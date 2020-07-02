using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;

namespace RollsMary.Agent.AgentService {
    partial class GetBlackListImportDtlResult {
        private string _ProhibitEndDateStr;
        public string ProhibitEndDateStr {
            get {
                _ProhibitEndDateStr = (ProhibitEndDate == null) ? "" : ((DateTime)ProhibitEndDate).ToString(ConstantString.STR_DATE);
                if (_ProhibitEndDateStr != "")
                    _ProhibitEndDateStr = (_ProhibitEndDateStr == ConstantString.STR_VALID_DATE_PERMANENT) ? Lang.DatePermanent : _ProhibitEndDateStr;
                return _ProhibitEndDateStr;
            }

        }
        public int wIndex_z { get; set; }

    }
}

using CRM.Marketing.MarketingService;
using CRM.Marketing.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Marketing.Provider {
    public class EventCodeSuggestionProvider : ISuggestionProvider {

        public void LoadData() {
            var __repository = new MarketingRepository();

            var _eventCodeLst = new List<Option>() { new Option { Title = string.Empty, Key = " " } };
            GetEventCodeListRp _rp = __repository.GetEventCodeList(new GetEventCodeListRt() { pStatus = string.Empty, pLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                _eventCodeLst.AddRange(_rp.wLst.Where(item => item.wStatus == 'A').Select(result => new Option { Title = result.wEventCode + " - " + result.Name, Key = result.RowID.ToString() }));

            EventCodeLst = _eventCodeLst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return EventCodeLst;
            return EventCodeLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> EventCodeLst { get; set; }
    }
}

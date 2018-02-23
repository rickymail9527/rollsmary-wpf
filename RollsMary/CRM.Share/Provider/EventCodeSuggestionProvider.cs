using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Share.Provider {

    public class EventCodeSuggestionProvider : ISuggestionProvider {
        private IShareRepository __repository;

        public EventCodeSuggestionProvider() {
            __repository = new ShareRepository();

            List<Option> _eventCodeLst = new List<Option>();
            _eventCodeLst.Add(new Option { Title = string.Empty, Key = " " });
            GetEventCodeList_ShareRp _rp = __repository.GetEventCodeList(new GetEventCodeList_ShareRt() { pStatus = string.Empty, pLangCd = LoginInfo.wUsrSysLang });
            if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0 && _rp.wLst.Count() > 0) {
                foreach (GetEventCodeListResult result in _rp.wLst.Where(item => item.wStatus == 'A'))
                    _eventCodeLst.Add(new Option { Title = result.wEventCode + " - " + result.Name, Key = result.RowID.ToString() });
            }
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
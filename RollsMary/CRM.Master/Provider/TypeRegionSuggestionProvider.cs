using CRM.Master.MasterService;
using CRM.Master.Service;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Master.Provider {
    public class TypeRegionSuggestionProvider : ISuggestionProvider {
        private IMasterRepository _repository;
        public TypeRegionSuggestionProvider() {
            _repository = new MasterRepository();
            ObservableCollection<Option> wTypeList = new ObservableCollection<Option>();
            GetLookupTypeRp _u = _repository.GetLookupType();
            wTypeList.Add(new Option { Title = string.Empty, Key = "" });

            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                foreach (GetLookupTypeResult result in _u.wLst)
                    wTypeList.Add(new Option { Title = result.wType, Key = result.wType.ToString() });
            }
            WTypeLst = wTypeList;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return WTypeLst;
            return WTypeLst
                     .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                     .ToList();
        }

        public IEnumerable<Option> WTypeLst { get; set; }
    }
}

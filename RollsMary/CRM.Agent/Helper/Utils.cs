using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Agent.Helper {
    public static class Utils {

        public static List<Option> LoadLookupData(string type, bool pIsShowCodeTitle = true) {

            List<Option> _lookUpLst = new List<Option>();
            _lookUpLst.Add(new Option { Title = string.Empty, Key = " " });
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == type).ToList()){
                    if (pIsShowCodeTitle)
                        _lookUpLst.Add(new Option { Title = result.wCode + " - " + result.wTitle, Key = result.wCode });
                    else
                        _lookUpLst.Add(new Option { Title = result.wTitle, Key = result.wCode });
                }                                    
            }
            return _lookUpLst;
        }

        public static ObservableCollection<Option> GetRollsMaryLookupList(string pType, bool pEmptyOption = true, bool pIsShowCodeTitle = true) {
            ObservableCollection<Option> lookupList = new ObservableCollection<Option>();
            if (pEmptyOption) {
                lookupList.Add(new Option { Title = string.Empty, Key = string.Empty });
            }
            if (SysInfo.mLookup != null && SysInfo.mLookup.Count > 0) {
                foreach (mLookupModel result in SysInfo.mLookup.Where(x => x.wType == pType).ToList()) {
                    if (pIsShowCodeTitle)
                        lookupList.Add(new Option { Title = result.wCode.Trim() + " - " + result.wTitle.Trim(), Key = result.wCode });
                    else
                        lookupList.Add(new Option { Title = result.wTitle.Trim(), Key = result.wCode });
                }
            }

            return lookupList;
        }

        public static ObservableCollection<Option> GetRollsMaryLookupWithSeqNo(string pType, bool pEmptyOption = true, bool pIsShowCodeTitle = true) {
            ObservableCollection<Option> lookupList = new ObservableCollection<Option>();
            if (pEmptyOption) {
                lookupList.Add(new Option { Title = string.Empty, Key = string.Empty });
            }
            if (SysInfo.mLookup != null && SysInfo.mLookup.Count > 0) {
                foreach (mLookupModel result in SysInfo.mLookup.Where(x => x.wType == pType).ToList()) {
                    if (pIsShowCodeTitle)
                        lookupList.Add(new Option { Title = result.wCode.Trim() + " - " + result.wTitle.Trim(), Key = result.wSeqNo.ToString() });
                    else
                        lookupList.Add(new Option { Title = result.wTitle.Trim(), Key = result.wCode });
                }
            }

            return lookupList;
        }

    }
}

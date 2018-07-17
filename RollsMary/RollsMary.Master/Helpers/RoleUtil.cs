using RollsMary.Master.MasterService;
using RollsMary.Master.Model;
using RollsMary.Share.Global;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Master.Helpers {
    public class RoleUtil {

        public static List<FunctionRowItemModel> GetFunctionItem(List<GetRoleFunctionList_ByRoleCdResult> pList, List<string> pActionTypeList, List<string> pOtherActionTypeList) {
            List<FunctionRowItemModel> _list = new List<FunctionRowItemModel>();
            var query = (from t in pList
                         group t by new { t.wFunctionCd, t.wParentCd } into grp
                         select new {
                             grp.Key.wFunctionCd,
                             grp.Key.wParentCd,
                             wSort = grp.Min(t => t.wSort)
                         }).ToList();
            //Rows
            foreach (var item in query) {

                ObservableCollection<FunctionColumnActionTypeModel> _itemList = new ObservableCollection<FunctionColumnActionTypeModel>();
                ObservableCollection<FunctionColumnActionTypeModel> _otherItemList = new ObservableCollection<FunctionColumnActionTypeModel>();
                //columns
                foreach (var _actionTypeStr in pActionTypeList) {
                    var _actionType = (from t in pList where t.wFunctionCd == item.wFunctionCd && t.wParentCd == item.wParentCd && t.wActionType == _actionTypeStr select t).FirstOrDefault();
                    _itemList.Add(new FunctionColumnActionTypeModel() {
                        wActionType = _actionTypeStr,
                        wIsChecked = (_actionType != null && _actionType.wRoleStatus != null && _actionType.wRoleStatus == 'A') ? true : false,
                        wIsShow = (_actionType != null) ? true : false,
                        wParentCd = item.wFunctionCd,
                        wFunctionParentCd = item.wParentCd
                    });

                }
                //Other Column
                foreach (var _actionTypeStr in pOtherActionTypeList) {
                    var _actionType = (from t in pList where t.wFunctionCd == item.wFunctionCd && t.wParentCd == item.wParentCd && t.wActionType == _actionTypeStr select t).FirstOrDefault();
                    if (_actionType != null) {
                        _otherItemList.Add(new FunctionColumnActionTypeModel() {
                            wActionType = _actionTypeStr,
                            wIsChecked = (_actionType != null && _actionType.wRoleStatus != null && _actionType.wRoleStatus == 'A') ? true : false,
                            wIsShow = (_actionType != null) ? true : false,
                            wParentCd = item.wFunctionCd,
                            wFunctionParentCd = item.wParentCd
                        });

                    }

                }
                //var _actionTypeList = (from t in pList where t.wFunctionCd == item.wFunctionCd select new { t.wActionType, t.wRoleStatus });
                //foreach (var sub in _actionTypeList) {
                //}
                //add Row
                string _title = Func.GetFunctionCodeLang(item.wFunctionCd);
                if (item.wParentCd != "ROOT" && item.wFunctionCd.Contains("DICJ")) {
                    _title = _title + Share.Resources.Lang.txtDICJ;
                }
                string _fullTitle = GetFullTitle(_title, item.wParentCd, pList);
                _list.Add(new FunctionRowItemModel() { wFunctionCd = item.wFunctionCd, wTitle = _title, wFullTitle = _fullTitle, wParentCd = item.wParentCd, wSort = item.wSort, ActionTypeList = _itemList, OtherActionTypeList = _otherItemList });
            }
            _list = _list.OrderBy(c => c.wSort).ToList();
            List<FunctionRowItemModel> _newList = new List<FunctionRowItemModel>();
            SetFunctionItemLevel(_newList, _list, "ROOT", 0);
            return _newList;
        }

        public static List<FunctionRowItemExtModel> GetFunctionItemByFunctionCd(List<GetRoleFunctionList_ByFunctionCdResult> pList, List<string> pActionTypeList, string pFunctionCd) {
            List<FunctionRowItemExtModel> _rtnList = new List<FunctionRowItemExtModel>();
            var query = (from t in pList
                         group t by new { t.wRoleRid } into grp
                         select new {
                             grp.Key.wRoleRid,
                             grp.Key,
                             wRoleTitle = grp.Min(t => t.wRoleTitle),
                             wRoleStatus = grp.Min(t => t.wRoleStatus),
                             wRoleCd = grp.Min(t => t.wRoleCd),
                             wCompNo = grp.Min(t => t.wCompNo),
                             wCageCodeIn = grp.Min(t => t.wCageCodeIn)
                         }).ToList();

            //Rows
            foreach (var item in query) {

                ObservableCollection<FunctionColumnActionTypeModel> _itemList = new ObservableCollection<FunctionColumnActionTypeModel>();
                //columns
                foreach (var _actionTypeStr in pActionTypeList) {
                    var _actionType = (from t in pList where t.wRoleRid == item.wRoleRid && t.wActionType == _actionTypeStr select t).FirstOrDefault();
                    _itemList.Add(new FunctionColumnActionTypeModel() {
                        wActionType = _actionTypeStr,
                        wIsChecked = (_actionType != null && _actionType.wRoleStatus == 'A') ? true : false,
                        wIsShow = true
                    });
                }
                _rtnList.Add(new FunctionRowItemExtModel() {
                    IsFromDb = true,
                    wRoleRid = item.wRoleRid,
                    wCompNo = item.wCompNo,
                    wCageCodeIn = item.wCageCodeIn,
                    wRoleCd = item.wRoleCd,
                    wFunctionCd = pFunctionCd,
                    wTitle = item.wRoleTitle,
                    wFullTitle = string.Format("{0}({1})", item.wRoleTitle, item.wRoleCd),
                    ActionTypeList = _itemList
                });
            }
            return _rtnList;
        }




        public static void SetFunctionItemLevel(List<FunctionRowItemModel> pNewList, List<FunctionRowItemModel> pList, string pParentCd, int pParentLevel) {
            foreach (var item in pList) {
                if (item.wParentCd == pParentCd) {
                    if (IsNewLineExist(pNewList, item)) {
                        continue;
                    }
                    item.wLevel = pParentLevel + 1;
                    pNewList.Add(item);
                    SetFunctionItemLevel(pNewList, pList, item.wFunctionCd, item.wLevel);
                }
            }
        }
        private static bool IsNewLineExist(List<FunctionRowItemModel> pNewList, FunctionRowItemModel pItem) {
            foreach (var item in pNewList) {
                if (pItem.wFunctionCd == item.wFunctionCd && pItem.wParentCd == item.wParentCd) {
                    return true;
                }
            }
            return false;
        }

        public static string GetFullTitle(string pFullTitle, string pParentCd, List<GetRoleFunctionList_ByRoleCdResult> pList) {
            if (pParentCd != "ROOT" && !string.IsNullOrEmpty(pParentCd)) {
                pFullTitle = string.Format("{0} > {1}", Func.GetFunctionCodeLang(pParentCd), pFullTitle);
                foreach (var item in pList) {
                    if (item.wFunctionCd == pParentCd) {
                        return GetFullTitle(pFullTitle, item.wParentCd, pList);
                    }
                }
            }
            return pFullTitle;
        }

        public static List<string> GetActionTypeList {
            get { return new List<string>() { "VIEW", "MENU", "SEARCH", "INSERT", "UPDATE", "DELETE", "PRINT", "EXPORT" }; }
        }

        public static List<string> GetOtherActionTypeList(List<GetRoleFunctionList_ByRoleCdResult> pList) {
            List<string> _commlst = GetActionTypeList;
            List<string> _otherList = new List<string>();
            var _varList = (from t in pList group t by new { t.wActionType } into grp select new { grp.Key.wActionType });
            foreach (var item in _varList) {
                if (!_commlst.Contains(item.wActionType)) {
                    _otherList.Add(item.wActionType);
                }
            }

            return _otherList;
        }

        /// <summary>
        /// for RoleFunctionItem
        /// </summary>
        public static List<string> GetActionTypeListByFunctionCd(List<GetFunction_ByFunctionCdResult> pList) {
            List<string> _commlst = GetActionTypeList;
            List<string> _rtnLst = new List<string>();
            var _varList = (from t in pList group t by new { t.wActionType } into grp select new { grp.Key.wActionType });
            foreach (var item in _commlst) {
                var _count = _varList.Where(c => c.wActionType == item).Count();
                if (_count > 0) {
                    _rtnLst.Add(item);
                }
            }
            foreach (var item in _varList) {
                if (!_rtnLst.Contains(item.wActionType)) {
                    _rtnLst.Add(item.wActionType);
                }
            }

            return _rtnLst;
        }

        public static ObservableCollection<FunctionColumnActionTypeModel> GetOrigActionTypeList(ObservableCollection<FunctionColumnActionTypeModel> pTitleList, FunctionRowItemModel pOrigRow) {

            ObservableCollection<FunctionColumnActionTypeModel> _rtnList = new ObservableCollection<FunctionColumnActionTypeModel>(pTitleList);
            var _origList = pOrigRow.ActionTypeList.Where(c => c.wIsShow == true && c.wIsChecked == true).ToList();
            var _origOtherList = pOrigRow.OtherActionTypeList.Where(c => c.wIsShow == true && c.wIsChecked == true).ToList();
            _origList.AddRange(_origOtherList);
            foreach (var item in _origList) {
                var _rtnItem = _rtnList.Where(c => c.wActionType == item.wActionType).FirstOrDefault();
                if (_rtnItem != null) {
                    _rtnItem.wIsChecked = item.wIsChecked;
                }
            }
            foreach (var item in _rtnList) {
                item.wIsShow = true;
            }
            return _rtnList;
        }

        public static ObservableCollection<FunctionColumnActionTypeModel> CopyActionTypeList(ObservableCollection<FunctionColumnActionTypeModel> pList) {
            ObservableCollection<FunctionColumnActionTypeModel> _rtnList = new ObservableCollection<FunctionColumnActionTypeModel>();
            foreach (var item in pList) {
                FunctionColumnActionTypeModel _copyitem = new FunctionColumnActionTypeModel() {
                    wActionType = item.wActionType,
                    wIsChecked = item.wIsChecked,
                    wIsShow = item.wIsShow,
                    wParentCd = item.wParentCd
                };
                _rtnList.Add(_copyitem);
            }
            return _rtnList;
        }

    }
}

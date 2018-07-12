using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Reflection;

namespace CRM.Share.Helper {

    public class CustomQueryView : GalaSoft.MvvmLight.ViewModelBase {

        #region Private Property

        private DataList<GetCustomQueryColumnLstResult> __customColumnAttributes;
        private GetCustomQueryResult __customQueryData;
        private DataList<GetCustomQueryFilterLstResult> __customQueryFilterLstData;
        private DataList<GetCustomQueryLstByTargetGroupResult> __customQueryLstByTargetGroupData;
        private IShareRepository __repository;
        private Option __visibleColumn;
        #endregion Private Property

        #region Public Property

        public DataList<GetCustomQueryColumnLstResult> CustomColumnAttributes {
            get { return __customColumnAttributes; }
            set {
                __customColumnAttributes = value;
            }
        }

        public GetCustomQueryResult CustomQueryData {
            get { return __customQueryData; }
            set {
                __customQueryData = value;
            }
        }

        public DataList<GetCustomQueryFilterLstResult> CustomQueryFilterLstData {
            get { return __customQueryFilterLstData; }
            set { __customQueryFilterLstData = value; }
        }

        public DataList<GetCustomQueryLstByTargetGroupResult> CustomQueryLstByTargetGroupData {
            get { return __customQueryLstByTargetGroupData; }
            set { __customQueryLstByTargetGroupData = value; }
        }

        public string SortedColumn { get; set; }

        public bool SortedColumnAcsc { get; set; }

        public string SortedColumnName { get; set; }

        public Option VisibleColumn {
            get { return __visibleColumn; }
            set {
                __visibleColumn = value;
                RaisePropertyChanged("VisibleColumn");
            }
        }
        #endregion Public Property

        #region Function
        public void StartLoadingCustomQueryView(bool pIsInit, string pQueryCategory, SearchPanelViewModel pSPVM, string pLangCd, Type pDataType, string pTargetGroupTable = "", long? pTargetGroupTableRid = 0, string pQueryCd = "") {
            try {
                Initialize(pQueryCategory, pTargetGroupTable, pTargetGroupTableRid);
                DataList<Option> _categoryLst = new DataList<Option>();

                if (pIsInit) {
                    _categoryLst = LoadCategory();
                    pSPVM.ItemList = _categoryLst;

                    if (_categoryLst.Where(obj => obj.IsSelected).FirstOrDefault() != null)
                        pQueryCd = _categoryLst.Where(obj => obj.IsSelected).FirstOrDefault().Key;
                }

                if (pQueryCd != "") {
                    LoadCustomQueryData(pQueryCd);
                    ConvertToAttributesList();
                    LoadCustomQueryFilter(pQueryCd, pLangCd);
                    LoadCustomQueryColumn(pDataType, pSPVM);
                    StartSettingCustomQueryView(false, pSPVM);

                    pSPVM.SearchPanelModel.Where(obj => obj.pName == "CustomQueryView").FirstOrDefault().pVisibility = true;
                    pSPVM.RefreshLayout();
                } else {
                    StartSettingCustomQueryView(true, pSPVM);

                    // Find out custom query user control name
                    string _containerName = pSPVM.SearchPanelModel.Where(obj => obj.pName == "CustomQueryView").Select(obj => (string)obj.pControl.ToString()).FirstOrDefault() + "VM";
                    // Find out which control is CustomQueryView
                    object _container = pSPVM.GetType().GetProperty(_containerName).GetValue(pSPVM, null);
                    //Set column check boxes List
                    _container.GetType().GetProperty("ItemList").SetValue(_container, new List<Option>());

                    pSPVM.SearchPanelModel.Where(obj => obj.pName == "CustomQueryView").FirstOrDefault().pVisibility = false;
                    pSPVM.RefreshLayout();
                }
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public void StartSettingCustomQueryView(bool pIsReset, SearchPanelViewModel pSPVM) {
            SetColumnVisibility(pIsReset, pSPVM);
            SetColumnSeq(pIsReset);
            SetCustomQueryFilter(pIsReset, pSPVM);
        }

        /// <summary>
        ///  Load All custom column into check boxes list
        /// </summary>
        /// <param name="pDataType">Data set Type</param>
        /// <param name="pSPVM">Search Panel</param>
        public void LoadCustomQueryColumn(Type pDataType, SearchPanelViewModel pSPVM) {
            // Find out custom query user control name
            string _containerName = pSPVM.SearchPanelModel.Where(obj => obj.pName == "CustomQueryView").Select(obj => (string)obj.pControl.ToString()).FirstOrDefault() + "VM";
            // Find out which control is CustomQueryView
            object _container = pSPVM.GetType().GetProperty(_containerName).GetValue(pSPVM, null);

            DataList<Option> _temp = typeof(CustomQueryView).GetMethod("LoadColumnName", BindingFlags.Instance | BindingFlags.NonPublic).MakeGenericMethod(pDataType).Invoke(this, null) as DataList<Option>;
            //Set column check boxes List
            _container.GetType().GetProperty("ItemList").SetValue(_container, _temp.ToList());
        }

        /// <summary>
        /// Initialize, reset and update UI Columns' visibility
        /// </summary>
        /// <param name="pIsInitOrResetAction">Flag pIsReset used to determine an action is reset or set up</param>
        /// <param name="pSPVM">Search Panel</param>
        private void SetColumnVisibility(bool pIsInitOrResetAction, SearchPanelViewModel pSPVM) {
            try {
                // Find out custom query user control name
                string _containerName = pSPVM.SearchPanelModel.Where(obj => obj.pName == "CustomQueryView").Select(obj => (string)obj.pControl.ToString()).FirstOrDefault() + "VM";
                // Find out which control is CustomQueryView
                object _container = pSPVM.GetType().GetProperty(_containerName).GetValue(pSPVM, null);
                // Find out column check boxes List
                _container = _container.GetType().GetProperty("ItemList").GetValue(_container, null);
                List<Option> _lst = _container as List<Option>;

                foreach (Option _item in _lst) {
                    // When Reset/Category is empty, all columns must be reverted to be visible and  its property isSelected must be true
                    if (pIsInitOrResetAction)
                        _item.IsSelected = true;

                    VisibleColumn.Key = _item.Key;
                    VisibleColumn.Title = _item.Title;
                    VisibleColumn.IsSelected = _item.IsSelected;
                }
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        /// <summary>
        /// Initialize, reset and update UI Columns' Sorting
        /// </summary>
        /// <param name="pIsInitOrResetAction">Flag pIsReset used to determine an action is reset or set up</param>
        private void SetColumnSeq(bool pIsInitOrResetAction) {
            try {
                // When Reset/Category is empty, remove sorting 
                // Column value will be set double space as reset
                if (!pIsInitOrResetAction) {
                    LoadSorting();
                } else {
                    SortedColumn = "  ";
                    SortedColumnAcsc = false;
                    SortedColumnName = "  ";
                }
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        /// <summary>
        /// Initialize, reset and update UI Columns' Filtering
        /// </summary>
        /// <param name="pIsInitOrResetAction">Flag pIsReset used to determine an action is reset or set up</param>
        /// <param name="pSPVM">Search Panel</param>
        private void SetCustomQueryFilter(bool pIsInitOrResetAction, SearchPanelViewModel pSPVM) {
            //When Reset/Category is empty, revert back to its original value and visibility 
            string _configStr = pSPVM.Get_Config();
            string _head;
            string _val;
            string _tail;
            foreach (SearchPanelModel _item in pSPVM.SearchPanelModel.Where(obj => obj.pName != null && obj.pName != "" && obj.pName != "CustomQueryView").ToList()) {
                _head = _configStr.Substring(0, _configStr.IndexOf("#", _configStr.IndexOf(_item.pControl.ToString() + "%")));
                _val = _head.Substring(_head.IndexOf(_item.pControl.ToString() + "%"));
                _tail = _configStr.Substring(_configStr.IndexOf("#", _configStr.IndexOf(_item.pControl.ToString() + "%")));

                if (pIsInitOrResetAction || CustomQueryFilterLstData == null || CustomQueryFilterLstData.Count() == 0 || !CustomQueryFilterLstData.Where(obj => obj.wFilterCode == _item.pName).Any()) {
                    if (!_item.pVisibility)
                        _item.pVisibility = true;

                    _val = _val.Contains("=") ? _val.Substring(0, _val.IndexOf("=") + 1) : "";

                } else {
                    string _defaultValue = CustomQueryFilterLstData.Where(obj => obj.wFilterCode == _item.pName).Select(obj => obj.wDefaultValue).FirstOrDefault() ?? "";
                    string _defaultValue2 = null;
                    char? _isVisible = CustomQueryFilterLstData.Where(obj => obj.wFilterCode == _item.pName).Select(obj => obj.wIsVisible).FirstOrDefault();

                    //Get LoginInfo property
                    if (_defaultValue.StartsWith("LoginInfo.")) {
                        _defaultValue = _defaultValue.Replace("LoginInfo.", "");
                        Type _loginType = typeof(LoginInfo);
                        _defaultValue = _loginType.GetProperty(_defaultValue).GetValue(_loginType, null).ToString();
                    }

                    //Get DateTime Month Beginning and End
                    if (_defaultValue == "DateTime.UtcNow.Month") {
                        //Get the days between the beginning of current month and current date
                        _defaultValue = ((DateTime.UtcNow.Day - 1) * -1).ToString();
                        //Get the last date of current month
                        DateTime _lastDateOfMonth = new DateTime(DateTime.UtcNow.Year, DateTime.UtcNow.Month, 1).AddMonths(1).AddDays(-1);
                        //Get the days between the end of current month and current date
                        _defaultValue2 = (_lastDateOfMonth.Day - DateTime.UtcNow.Day).ToString();
                    } else {
                        _defaultValue2 = CustomQueryFilterLstData.Where(obj => obj.wFilterCode == _item.pName.Replace("From", "To")).Select(obj => obj.wDefaultValue).FirstOrDefault();
                    }


                    //Handle Visibility
                    if (_isVisible == 'Y')
                        _item.pVisibility = true;
                    else if (_isVisible == 'N')
                        _item.pVisibility = false;

                    //Handle Value
                    //if (_defaultValue != "") {
                    if (!_val.Contains("="))
                        _val = _defaultValue;
                    else if (!_val.Contains("&"))
                        _val = _val.Substring(0, _val.IndexOf("=") + 1) + _defaultValue;
                    else {
                        string _tailInVal = _val.Substring(_val.IndexOf("&"));
                        _val = _val.Substring(0, _val.IndexOf("=") + 1) + _defaultValue;

                        while (_tailInVal.Contains("&")) {
                            int _nextAndOP = _tailInVal.IndexOf("&", _tailInVal.IndexOf("=") + 1);
                            string _headInTail = _tailInVal.Substring(0, _tailInVal.IndexOf("=") + 1);
                            if (_headInTail.Contains("wToDate")) {
                                _val += _headInTail + (_defaultValue2 ?? _defaultValue);
                            } else {
                                _val += _headInTail + _defaultValue;
                            }
                            _tailInVal = _nextAndOP >= 0 ? _tailInVal.Substring(_tailInVal.IndexOf("&", _tailInVal.IndexOf("=") + 1)) : "";
                        }

                    }

                    //_val = _val.Contains("=") ? _val.Substring(0, _val.IndexOf("=") + 1) + _defaultValue : _defaultValue;
                    //}
                }

                _head = _head.Replace(_head.Substring(_head.IndexOf(_item.pControl.ToString() + "%")), _val);
                _configStr = _head + _tail;
            }

            if (_configStr != "")
                pSPVM.Set_Config(_configStr);

            pSPVM.RefreshLayout();
        }

        private void Initialize(string pQueryCateogry, string pTargetGroupTable = "", long? pTargetGroupTableRid = 0) {
            __repository = new ShareRepository();
            CustomQueryLstByTargetGroupData = null;
            CustomQueryData = null;
            CustomColumnAttributes = null;
            CustomQueryFilterLstData = null;
            LoadCustomQueryLstByTargetGroup(pQueryCateogry, pTargetGroupTable, pTargetGroupTableRid);
        }

        private DataList<Option> LoadCategory() {
            try {
                DataList<Option> _itemList = new DataList<Option>();

                if (CustomQueryLstByTargetGroupData == null || CustomQueryLstByTargetGroupData.Count() <= 0)
                    return _itemList;

                _itemList.Add(new Option());
                foreach (GetCustomQueryLstByTargetGroupResult _item in CustomQueryLstByTargetGroupData)
                    _itemList.Add(new Option() { Key = _item.wQueryCd, Title = _item.wQueryName, IsSelected = _item.wIsDefault == 'Y' });

                return _itemList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        private void LoadCustomQueryData(string pQueryCd) {
            try {
                if (CustomQueryLstByTargetGroupData == null || CustomQueryLstByTargetGroupData.Count() == 0)
                    return;

                long? _customQueryRid = CustomQueryLstByTargetGroupData.Where(obj => obj.wQueryCd == pQueryCd).Select(obj => obj.RowID).FirstOrDefault();

                if (_customQueryRid == 0 || _customQueryRid == null)
                    return;

                GetCustomQuery_ShareRt _rt = new GetCustomQuery_ShareRt() {
                    pRowID = (long)_customQueryRid,
                    bIp = LoginInfo.wCurrentIp
                };

                GetCustomQuery_ShareRp _u = __repository.GetCustomQuery(_rt);

                if (_u.msg == "OK") {
                    GetCustomQueryResult[] _lst = _u.wLst;
                    CustomQueryData = _lst.FirstOrDefault();
                }
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        private void ConvertToAttributesList() {
            try {
                if (CustomQueryData == null || CustomQueryData.wColumnListStr == null)
                    return;

                DataList<GetCustomQueryColumnLstResult> _customColumnAttributes = new DataList<GetCustomQueryColumnLstResult>();
                List<string> _columnListStrLst = CustomQueryData.wColumnListStr.Split('|').ToList();
                string[] _attributesLst;

                _columnListStrLst.RemoveAll(obj => obj == "");
                foreach (string _columnListStr in _columnListStrLst) {
                    _attributesLst = _columnListStr.Split(',').ToArray();

                    _customColumnAttributes.Add(new GetCustomQueryColumnLstResult() {
                        wColumnCode = _attributesLst[0],
                        wIsVisible = Char.Parse(_attributesLst[1]),
                        wAllowSelect = Char.Parse(_attributesLst[2]),
                        wAllowSortAcsc = Char.Parse(_attributesLst[3]),
                        wAllowSortDesc = Char.Parse(_attributesLst[4])
                    });
                }

                CustomColumnAttributes = _customColumnAttributes;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        private void LoadCustomQueryFilter(string pQueryCd, string pLangCd) {
            try {
                if (CustomQueryLstByTargetGroupData == null || CustomQueryLstByTargetGroupData.Count() == 0)
                    return;

                long? _customQueryRid = CustomQueryLstByTargetGroupData.Where(obj => obj.wQueryCd == pQueryCd).Select(obj => obj.RowID).FirstOrDefault();

                if (_customQueryRid == 0 || _customQueryRid == null)
                    return;

                GetCustomQueryFilterLst_ShareRt _rt = new GetCustomQueryFilterLst_ShareRt() {
                    pCustomQueryRid = (long)_customQueryRid,
                    pStatus = 'A',
                    pLangCd = pLangCd,
                    pPageNum = 1,
                    pPageSize = Int32.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };

                GetCustomQueryFilterLst_ShareRp _u = __repository.GetCustomQueryFilterLst(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetCustomQueryFilterLstResult[] _lst = _u.wLst;
                        CustomQueryFilterLstData = new DataList<GetCustomQueryFilterLstResult>(_lst);
                    } else if (CustomQueryFilterLstData != null)
                        CustomQueryFilterLstData.Clear();
                }
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        private void LoadCustomQueryLstByTargetGroup(string pQueryCateogry, string pTargetGroupTable = "", long? pTargetGroupTableRid = 0) {
            try {
                GetCustomQueryLstByTargetGroup_ShareRt _rt = new GetCustomQueryLstByTargetGroup_ShareRt() {
                    pQueryCategory = pQueryCateogry,
                    pTargetGroupTable = pTargetGroupTable,
                    pTargetGroupTableRid = pTargetGroupTableRid,
                    bIp = LoginInfo.wCurrentIp
                };

                GetCustomQueryLstByTargetGroup_ShareRp _u = __repository.GetCustomQueryLstByTargetGroup(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetCustomQueryLstByTargetGroupResult[] _lst = _u.wLst;
                        CustomQueryLstByTargetGroupData = new DataList<GetCustomQueryLstByTargetGroupResult>(_lst);
                    } else if (CustomQueryLstByTargetGroupData != null) {
                        CustomQueryLstByTargetGroupData.Clear();
                    }
                }
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        private DataList<Option> LoadColumnName<T>() where T : new() {
            DataList<Option> _columnNameLst = new DataList<Option>();
            GetCustomQueryColumnLstResult _attributes = new GetCustomQueryColumnLstResult();
            T _classObj = new T();
            string _columnName;

            try {
                foreach (PropertyDescriptor property in TypeDescriptor.GetProperties(_classObj)) {
                    _columnName = property.Name;
                    if (CustomColumnAttributes == null) {
                        _columnName = "txtQuery" + _columnName.Substring(1);

                        _columnNameLst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(_columnName), Key = property.Name, IsSelected = true });
                    } else {
                        _attributes = CustomColumnAttributes.Where(obj => obj.wColumnCode == _columnName).FirstOrDefault();

                        //if (_attributes == null || (_attributes.wAllowSelect == 'Y')) {
                        _columnName = "txtQuery" + _columnName.Substring(1);

                        _columnNameLst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(_columnName), Key = property.Name, IsSelected = _attributes == null ? true : (_attributes.wIsVisible == 'Y'), IsEnabled = _attributes == null ? true : (_attributes.wAllowSelect == 'Y') });
                    }
                }

                return _columnNameLst;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        private void LoadSorting() {
            try {
                if (CustomColumnAttributes == null || CustomColumnAttributes.Count() == 0) {
                    SortedColumn = " ";
                    SortedColumnAcsc = false;
                    SortedColumnName = " ";
                    return;
                }

                if (CustomColumnAttributes.Where(obj => obj.wAllowSortAcsc == 'Y' || obj.wAllowSortDesc == 'Y').Count() != 1) {
                    SortedColumn = " ";
                    SortedColumnAcsc = false;
                    SortedColumnName = " ";
                    return;
                }

                GetCustomQueryColumnLstResult _customColumnAttributes = CustomColumnAttributes.Where(obj => obj.wAllowSortAcsc == 'Y' || obj.wAllowSortDesc == 'Y').FirstOrDefault();

                if (_customColumnAttributes == null) {
                    SortedColumn = " ";
                    SortedColumnAcsc = false;
                    SortedColumnName = " ";
                    return;
                }

                if (_customColumnAttributes.wAllowSortAcsc == 'Y')
                    SortedColumn = "|" + _customColumnAttributes.wColumnCode + "|";
                else
                    SortedColumn = "|" + _customColumnAttributes.wColumnCode + "_DESC|";

                SortedColumnAcsc = _customColumnAttributes.wAllowSortAcsc == 'Y';

                SortedColumnName = RollsMary.Share.Utils.GetLangByKey("txtQuery" + _customColumnAttributes.wColumnCode.Substring(1));
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        private void LoadSorting(ref string pSortedColumn, ref bool pSortedColumnOrder, ref string pSortedColumnName) {
            //public void LoadSorting() {
            try {
                if (CustomColumnAttributes == null || CustomColumnAttributes.Count() == 0) {
                    pSortedColumn = " ";
                    pSortedColumnOrder = false;
                    pSortedColumnName = " ";
                    return;
                }

                if (CustomColumnAttributes.Where(obj => obj.wAllowSortAcsc == 'Y' || obj.wAllowSortDesc == 'Y').Count() != 1) {
                    pSortedColumn = " ";
                    pSortedColumnOrder = false;
                    pSortedColumnName = " ";
                    return;
                }

                GetCustomQueryColumnLstResult _customColumnAttributes = CustomColumnAttributes.Where(obj => obj.wAllowSortAcsc == 'Y' || obj.wAllowSortDesc == 'Y').FirstOrDefault();

                if (_customColumnAttributes == null) {
                    pSortedColumn = " ";
                    pSortedColumnOrder = false;
                    pSortedColumnName = " ";
                    return;
                }

                if (_customColumnAttributes.wAllowSortAcsc == 'Y')
                    pSortedColumn = "|" + _customColumnAttributes.wColumnCode + "|";
                else
                    pSortedColumn = "|" + _customColumnAttributes.wColumnCode + "_DESC|";

                pSortedColumnOrder = _customColumnAttributes.wAllowSortAcsc == 'Y';

                pSortedColumnName = RollsMary.Share.Utils.GetLangByKey("txtQuery" + _customColumnAttributes.wColumnCode.Substring(1));
            } catch (Exception _ex) {
                throw _ex;
            }
        }
        #endregion Function
    }
}
using System.Collections.Generic;
using System.Linq;
using System.Collections.ObjectModel;
using GalaSoft.MvvmLight;

namespace RollsMary.Master.Model {
    public class FunctionRowItemModel : ObservableObject {

        public List<FunctionRowItemModel> SubTreeList { get; set; }

        public string wFunctionCd { get; set; }

        public string wTitle { get; set; }

        public string wFullTitle { get; set; }

        public int wListSort { get; set; }

        public int wFunctionCdRefNum {
            get { return _wDbFunctionCdRefNum + ((wIsHasActionChecked == true) ? 1 : 0); }
        }

        public bool wIsHasActionChecked {
            get {
                bool _isChecked = false;
                if (_ActionTypeList != null && _ActionTypeList.Count() > 0) {
                    foreach (var item in _ActionTypeList) {
                        if (item.wIsChecked) {
                            return true;
                        }
                    }
                }
                if (_OtherActionTypeList != null && _OtherActionTypeList.Count() > 0) {
                    foreach (var item in _OtherActionTypeList) {
                        if (item.wIsChecked) {
                            return true;
                        }
                    }
                }
                return _isChecked;
            }
        }

        private int _wDbFunctionCdRefNum = 0;

        public int wDbFunctionCdRefNum {
            get { return _wDbFunctionCdRefNum; }
            set {
                Set(() => wDbFunctionCdRefNum, ref _wDbFunctionCdRefNum, value);
                RaisePropertyChanged("wFunctionCdRefNum");
            }
        }



        public string wParentCd { get; set; }

        public int? wSort { get; set; }

        public int wLevel { get; set; }

        private bool _IsSelected = true;

        public bool IsSelected {
            get { return _IsSelected; }
            set { Set(() => IsSelected, ref _IsSelected, value); }
        }


        private bool _wIsSelectRowAll = false;

        public bool wIsSelectRowAll {
            get { return _wIsSelectRowAll; }
            set {
                Set(() => wIsSelectRowAll, ref _wIsSelectRowAll, value);
                foreach (var item in ActionTypeList) {
                    if (item.wIsShow) {
                        item.wIsChecked = wIsSelectRowAll;
                    }
                }
                foreach (var item in OtherActionTypeList) {
                    if (item.wIsShow) {
                        item.wIsChecked = wIsSelectRowAll;
                    }
                }
            }
        }


        private bool _IsExpandedTree = true;
        /// <summary>
        /// 展開或不展開Tree
        /// </summary>
        public bool IsExpandedTree {
            get { return _IsExpandedTree; }
            set { Set(() => IsExpandedTree, ref _IsExpandedTree, value); }
        }

        private bool _IsHasExpend = false;
        /// <summary>
        /// 是否有Tree(ROOT下面，並且包括Sub Function才顯示Tree)
        /// </summary>
        public bool IsHasExpend {
            get { return _IsHasExpend; }
            set {
                Set(() => IsHasExpend, ref _IsHasExpend, value);
                RaisePropertyChanged("IsShowTree");
            }
        }

        /// <summary>
        /// IsHasExpend  &  !IsHiddenSubTree 才顯示Tree圖標
        /// </summary>
        public bool IsShowTree {
            get { return !_IsHiddenSubTree && _IsHasExpend; }

        }

        private bool _IsHiddenSubTree;
        /// <summary>
        /// 整個權限是否需要顯示Tree的圖標, From RoleDtlViewModel 屬性
        /// </summary>
        public bool IsHiddenSubTree {
            get { return _IsHiddenSubTree; }
            set {
                _IsHiddenSubTree = value;
                RaisePropertyChanged("IsShowTree");
            }
        }



        private bool _IsHidden = false;

        public bool IsHidden {
            get { return _IsHidden; }
            set { Set(() => IsHidden, ref _IsHidden, value); }
        }
        private ObservableCollection<FunctionColumnActionTypeModel> _ActionTypeList = new ObservableCollection<FunctionColumnActionTypeModel>();

        public ObservableCollection<FunctionColumnActionTypeModel> ActionTypeList {
            get { return _ActionTypeList; }
            set { _ActionTypeList = value; }
        }

        private ObservableCollection<FunctionColumnActionTypeModel> _OtherActionTypeList = new ObservableCollection<FunctionColumnActionTypeModel>();

        public ObservableCollection<FunctionColumnActionTypeModel> OtherActionTypeList {
            get { return _OtherActionTypeList; }
            set { _OtherActionTypeList = value; }
        }

        public bool IsIncludeActionType(string pActionType) {
            bool _isInclude = false;
            FunctionColumnActionTypeModel _item = _ActionTypeList.Where(s => s.wActionType == pActionType && s.wIsShow).FirstOrDefault();
            if (_item==null) {
                _item = _OtherActionTypeList.Where(s => s.wActionType == pActionType).FirstOrDefault();
            }
            if (_item!=null) {
                _isInclude = true;
            }
            return _isInclude;
        }



    }
}

using GalaSoft.MvvmLight.Command;
using RollsMary.Share.Global.Constants;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcPagerViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcPagerViewModel>(TypeKey);
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCPAGER;
            ModuleTitle = "Uc Pager";
        }

        #region Binding

        /*
         * CurrentPage
         * TotalPage
         * PageSize
         * VisPageSize
         */

        private int __pageNum = 1;

        public int PageNum {
            get { return __pageNum; }
            set {
                if (value > TotalPage && TotalPage > 0) {
                    value = TotalPage;
                } else if (value < 1 && TotalPage > 0) {
                    value = 1;
                }

                __pageNum = value;
                RaisePropertyChanged("PageNum");
                RaiseIsEnable();
            }
        }

        private int __recourdCount = 0;

        public int RecordCount {
            get { return __recourdCount; }
            set {
                Set(() => RecordCount, ref __recourdCount, value);
                TotalPage = (RecordCount + PageSize - 1) / PageSize;
            }
        }

        private int __totalPage = 0;

        public int TotalPage {
            get { return __totalPage; }
            set {
                Set(() => TotalPage, ref __totalPage, value);
                ReadOnly_PageNum = value < 1;
                RaiseIsEnable();
            }
        }

        private int __pageSize = 20;

        public int PageSize {
            get { return __pageSize; }
            set { Set(() => PageSize, ref __pageSize, value); }
        }

        private List<string> __sortParamList = new List<string>();

        public List<string> SortParamList {
            get { return __sortParamList; }
            set { Set(() => SortParamList, ref __sortParamList, value); }
        }

        private string __sortParam = "";

        public string SortParam {
            get { return __sortParam; }
            set { Set(() => SortParam, ref __sortParam, value); }
        }

        private bool __readOnly_PageNum = true;

        public bool ReadOnly_PageNum {
            get { return __readOnly_PageNum; }
            set { Set(() => ReadOnly_PageNum, ref __readOnly_PageNum, value); }
        }

        private Visibility __visPageSize = Visibility.Collapsed;

        public Visibility VisPageSize {
            get { return __visPageSize; }
            set { Set(() => VisPageSize, ref __visPageSize, value); }
        }

        private Visibility __visRecordCount = Visibility.Visible;

        public Visibility VisRecordCount {
            get { return __visRecordCount; }
            set { Set(() => VisRecordCount, ref __visRecordCount, value); }
        }

        public bool IsEnableFirstPageCmd {
            get {
                if (PageNum != 1 && TotalPage > 0) {
                    return true;
                }
                return false;
            }
        }

        public bool IsEnableLastPageCmd {
            get {
                if (TotalPage > 0 && PageNum != TotalPage) {
                    return true;
                }
                return false;
            }
        }

        private bool __useNewStyle = false;
        public bool UseNewStyle {
            get { return __useNewStyle; }
            set { Set(() => UseNewStyle, ref __useNewStyle, value); }
        }

        #endregion Binding

        #region Command

        /*
         * FirstPageCmd
         * PrevPageCmd
         * NextPageCmd
         * LastPageCmd
         */

        private ICommand _FirstPageCmd;

        public ICommand FirstPageCmd {
            get {
                if (_FirstPageCmd == null) {
                    _FirstPageCmd = new RelayCommand(() => FirstPage());
                }
                return _FirstPageCmd;
            }
        }

        private ICommand _PrevPageCmd;

        public ICommand PrevPageCmd {
            get {
                if (_PrevPageCmd == null) {
                    _PrevPageCmd = new RelayCommand(() => PrevPage());
                }
                return _PrevPageCmd;
            }
        }

        private ICommand _NextPageCmd;

        public ICommand NextPageCmd {
            get {
                if (_NextPageCmd == null) {
                    _NextPageCmd = new RelayCommand(() => NextPage());
                }
                return _NextPageCmd;
            }
        }

        private ICommand _LastPageCmd;

        public ICommand LastPageCmd {
            get {
                if (_LastPageCmd == null) {
                    _LastPageCmd = new RelayCommand(() => LastPage());
                }
                return _LastPageCmd;
            }
        }

        #endregion Command

        #region Function

        private void FirstPage() {
            PageNum = 1;
            RaiseIsEnable();
        }

        private void PrevPage() {
            PageNum = PageNum - 1 <= 0 ? 1 : PageNum - 1;
            RaiseIsEnable();
        }

        private void NextPage() {
            PageNum = PageNum + 1 >= TotalPage ? (TotalPage == 0 ? 1 : TotalPage) : PageNum + 1;
            RaiseIsEnable();
        }

        private void LastPage() {
            PageNum = TotalPage == 0 ? 1 : TotalPage;
            RaiseIsEnable();
        }

        private void RaiseIsEnable() {
            RaisePropertyChanged("IsEnableFirstPageCmd");
            RaisePropertyChanged("IsEnableLastPageCmd");
        }

        public void ApplySortField(string pFieldName, ref bool pIsAscending) {
            string _fieldNameAsc = pFieldName;
            string _fieldNameDesc = pFieldName + "_DESC";

            if (__sortParamList.Contains(_fieldNameAsc)) {
                //sort 1
                __sortParamList.Clear();

                //sort Multi
                //__sortParamList.Remove(_fieldNameAsc);

                __sortParamList.Insert(0, _fieldNameDesc);
                pIsAscending = false;
            } else if (__sortParamList.Contains(_fieldNameDesc)) {
                //sort 1
                __sortParamList.Clear();

                //sort Multi
                //__sortParamList.Remove(_fieldNameDesc);

                __sortParamList.Insert(0, _fieldNameAsc);
                pIsAscending = true;
            } else {
                __sortParamList.Insert(0, _fieldNameAsc);
                pIsAscending = true;
            }

            SortParam = "|" + string.Join("|", __sortParamList.ToArray()) + "|";
        }

        public void InitSortParam(string pSortParam, bool pTrigger) {
            List<string> _defaultFieldList = pSortParam.Split('|').Where(w => !string.IsNullOrEmpty(w)).ToList();
            __sortParamList = _defaultFieldList;

            if (pTrigger)
                SortParam = pSortParam;
            else
                __sortParam = pSortParam;
        }

        #endregion Function
    }
}
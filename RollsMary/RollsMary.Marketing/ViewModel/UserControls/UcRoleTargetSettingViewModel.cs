using GalaSoft.MvvmLight.Command;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Marketing.ViewModel.UserControls {
    public class UcRoleTargetSettingViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcRoleTargetSettingViewModel>(TypeKey);
        }

        private MarketingRepository _repository = new MarketingRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROLETARGETDTL;
            //@@ ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        private List<GetRoleTargetDtlResult> __TmpDelLst = new List<GetRoleTargetDtlResult>();

        private DataList<GetRoleTargetDtlResult> __GetRoleTargetDtlData = null;
        public DataList<GetRoleTargetDtlResult> GetRoleTargetDtlData {
            get {
                if (__GetRoleTargetDtlData == null) {
                    __GetRoleTargetDtlData = new DataList<GetRoleTargetDtlResult>();

                }
                __GetRoleTargetDtlData.ItemPropertyChanged -= __GetRoleTargetDtlData_ItemPropertyChanged;
                __GetRoleTargetDtlData.ItemPropertyChanged += __GetRoleTargetDtlData_ItemPropertyChanged;
                return __GetRoleTargetDtlData;
            }
            set {
                Set(() => GetRoleTargetDtlData, ref __GetRoleTargetDtlData, value);
            }
        }

        private void __GetRoleTargetDtlData_ItemPropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            GetRoleTargetDtlResult _r = (GetRoleTargetDtlResult)sender;

            switch (e.PropertyName) {
                case "wType":
                    if (__TmpDelLst.Select(s => s.wType).Contains(_r.wType)) {
                        _r.RowID = __TmpDelLst.Where(m => m.wType == _r.wType).Select(s => s.RowID).FirstOrDefault();
                        _r.RecordState = "U";

                        __TmpDelLst.RemoveAll(m => m.wType == _r.wType);
                    }
                    break;
            }
        }

        private List<OptionList> __RoleTargetOptionLst = null;
        public List<OptionList> RoleTargetOptionLst {
            get {
                return __RoleTargetOptionLst;
            }
            set {
                Set(() => RoleTargetOptionLst, ref __RoleTargetOptionLst, value);
            }
        }

        private GetRoleTargetRt _paramIn;
        public GetRoleTargetRt paramIn {
            get {
                return _paramIn;
            }
            set {
                Set(() => paramIn, ref _paramIn, value);
            }
        }

        private string _wCategory;
        public string wCategory {
            get {
                return _wCategory;
            }
            set {
                Set(() => wCategory, ref _wCategory, value);
            }
        }

        private string _wCategoryTitle;
        public string wCategoryTitle {
            get {
                return _wCategoryTitle;
            }
            set {
                Set(() => wCategoryTitle, ref _wCategoryTitle, value);
            }
        }

        //private ObservableCollection<GetRoleTargetDtlResult> __ItemRatio_Display;
        //public ObservableCollection<GetRoleTargetDtlResult> ItemRatio_Display {
        //    get { return __ItemRatio_Display; }
        //    set {
        //        Set(() => ItemRatio_Display, ref __ItemRatio_Display, value);
        //    }
        //}


        //Command Function
        public ICommand _DelTarget;
        public ICommand DelTarget {
            get {
                if (_DelTarget == null) {
                    _DelTarget = new RelayCommand<GetRoleTargetDtlResult>(
                       (param) => this.OnDelTargetCommand(param));
                }
                return _DelTarget;
            }
        }

        public ICommand _AddTarget;
        public ICommand AddTarget {
            get {
                if (_AddTarget == null) {
                    _AddTarget = new RelayCommand(() => this.OnAddTargetCommand());
                }
                return _AddTarget;
            }
        }

        #region Function

        private void OnAddTargetCommand() {
            GetRoleTargetDtlData.Add(new GetRoleTargetDtlResult {
                RowID = 0,
                wCategory = wCategory,
                wDeptRid = _paramIn.pDeptRid,
                wGroupID = _paramIn.pGroupID,
                wYearMth = _paramIn.pYearMth,
                wRole = _paramIn.pRole,
                wStatus = 'A',
                wUpdDt = DateTime.Now
            });

        }

        private void OnDelTargetCommand(GetRoleTargetDtlResult param) {
            GetRoleTargetDtlData.Remove(param);
            __TmpDelLst.Add(param);
        }

        public DataList<GetRoleTargetDtlResult> GetChanges() {
            return GetRoleTargetDtlData.GetChange();
        }

        #endregion

    }
}
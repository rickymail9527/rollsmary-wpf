using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;

using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Resources;
using RollsMary.Master.Service;
using RollsMary.Master.MasterService;
using RollsMary.Share.Global.Constants;

using System.Collections.ObjectModel;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;
using System;

namespace RollsMary.Master.ViewModel {
    public class RollingCapitalLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        private MasterRepository _repository = new MasterRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CREDITCONTROL_CONTACTHISTORY;
            ModuleTitle = Lang.txtContactRecord;

            TitleName = Lang.txtContactRecord;
            base.Set_ViewModel();
        }

        public override void Preload() {
            _UcPagerVM.PageNum = 1;
            base.Preload();
        }

        #region Data Binding

        private ObservableCollection<GetCounterRollingPrincipalDtlResult> _RollingCapitalData;
        public ObservableCollection<GetCounterRollingPrincipalDtlResult> RollingCapitalData { get { return _RollingCapitalData; } set { Set(() => RollingCapitalData, ref _RollingCapitalData, value); } }


        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }
        #endregion
               
        #region Function
        private async void Load_CounterRollingPrincipal(string pTranNo, int pPageNum, int pPageSize) {

            GetCounterRollingPrincipalDtlRp _u = await _repository.GetCounterRollingPrincipalDtl(new GetCounterRollingPrincipalDtlRt() { pTranNo = pTranNo, bPageNum = pPageNum, bPageSize = pPageSize });

            if (_u.wRecordCount > 0) {
                RollingCapitalData = new ObservableCollection<GetCounterRollingPrincipalDtlResult>(_u.wLst);
                _UcPagerVM.RecordCount = RollingCapitalData.Count();
            } else {
                RollingCapitalData = null;
                _UcPagerVM.RecordCount = 0;
            }
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    Load_CounterRollingPrincipal(((RollingTranModel)PopupParam).wTranNo, _UcPagerVM.PageNum, _UcPagerVM.PageSize);
                    break;
            }
        }

        #endregion

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            base.Cleanup();
        }

    }

}
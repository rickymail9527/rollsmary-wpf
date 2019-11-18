using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System;
using System.Collections.ObjectModel;

namespace RollsMary.TeleBet.ViewModel {
    public class CustChipTranDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CustChipTranDtlViewModel>(TypeKey);
        }

        #region private properties
        private ITelebetRepository _repository;
        #endregion private properties

        #region Constructor
        public CustChipTranDtlViewModel(ITelebetRepository pRepository) {
            _repository = pRepository;
        }
        #endregion

        #region "getters and setters"
        private decimal _TotalAmount;

        public decimal TotalAmount {
            get { return _TotalAmount; }
            set { Set(() => TotalAmount, ref _TotalAmount, value); }
        }

        private ObservableCollection<GetCustomerChipTranByCustRidResult> _CustomerChipTranByCustRidResult;

        public ObservableCollection<GetCustomerChipTranByCustRidResult> CustomerChipTranByCustRidResult {
            get { return _CustomerChipTranByCustRidResult; }
            set { Set(() => CustomerChipTranByCustRidResult, ref _CustomerChipTranByCustRidResult, value); }
        }
        #endregion  "getters and setters"

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CUSTCHIPTRANDTL;
            ModuleTitle = Lang.txtCustChipTranTBShift;

            SetDtlTitleName(Lang.txtCustChipTranTBShift);
            base.Set_ViewModel();
        }
        public override void Preload() {
            LoadData();
            base.Preload();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //	base.Base_ListViewExport<GetCustomerChipTranByCustRidResult>(pListView);
        //}

        #endregion

        private async void LoadData() {
            if (ParamIn.bData != null) {
                var pData = ParamIn.bData.CastWithPropertyNames<GetCustomerTelbResult>();
            }

            try {
                IsBusy = true;

                GetCustomerChipTranByCustRidRt pRt = new GetCustomerChipTranByCustRidRt();
                if (ParamIn.bData != null) {
                    pRt.pCustomerRid = ParamIn.bData.CastWithPropertyNames<GetCustomerTelbResult>().RowID;
                    GetCustomerChipTranByCustRidRp _rp = new GetCustomerChipTranByCustRidRp();
                    _rp = await _repository.GetCustomerChipTranByCustRid(pRt);
                    if (_rp.msg == "OK") {
                        if (_rp.wRecordCount > 0) {
                            CustomerChipTranByCustRidResult = new ObservableCollection<GetCustomerChipTranByCustRidResult>(_rp.wLst);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    }
                }
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }
    }
}

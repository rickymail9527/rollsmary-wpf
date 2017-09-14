using GalaSoft.MvvmLight.Command;
using RollsMary.CreditControl.CreditControlService;
using RollsMary.CreditControl.Model;
using RollsMary.CreditControl.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;



namespace RollsMary.CreditControl.ViewModel {
    public class CCAgentChipAmountByCurrCodeViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CCAgentChipAmountByCurrCodeViewModel>(TypeKey);
        }

        private Service.ICreditControlRepository __irepository;
        private CreditControlRepository _repository = new CreditControlRepository();
        private Share.Helper.Converters.Amount10kConvertor __converter_10K = new Share.Helper.Converters.Amount10kConvertor();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CREDITCONTROL_CREDIT;
            ModuleTitle = "";//Lang.txtContactRecord;

            TitleName = "";// Lang.txtContactRecord;
            base.Set_ViewModel();
        }

        private ICommand _PopPageCommand;
        public ICommand PopPageCommand {
            get {
                if (_PopPageCommand == null) {
                    _PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param as object));
                }
                return _PopPageCommand;
            }
        }

        public CCAgentChipAmountByCurrCodeViewModel(Service.ICreditControlRepository pRepository) {
            __irepository = pRepository;
        }

        public override void Preload() {
            Load_Store(((AgentCreditControlModel)ParamIn).bAgentCodeIn);
            base.Preload();
        }

        #region Data Binding

        private ObservableCollection<GetCreditControl_AmountByCurrCodeResult> __CompAll_Summary;
        public ObservableCollection<GetCreditControl_AmountByCurrCodeResult> CompAll_Summary { get { return __CompAll_Summary; } set { Set(() => CompAll_Summary, ref __CompAll_Summary, value); } }

        #endregion

        #region Function

        private async void Load_Store(string pAgentCodeIn) {
            IsBusy = true;
            try {

                GetCreditControl_AmountByCurrCodeRp _u = await _repository.GetCreditControl_AmountByCurrCodeAsync(new GetCreditControl_AmountByCurrCodeRt() {
                    pAgentCodeIn = pAgentCodeIn
                });

                if (_u.msg == "OK") {
                    CompAll_Summary = new ObservableCollection<GetCreditControl_AmountByCurrCodeResult>(_u.wLst);

                } else {
                    CompAll_Summary = null;

                }
            } finally {
                IsBusy = false;
            }
        }


        private void Pop_Page(object pValue) {
            string _pPage = (pValue as object[])[0].ToString();
            object _pRecord = (pValue as object[]).Count() > 1 ? (pValue as object[])[1] : null;
            string _pLocation = (pValue as object[]).Count() > 2 ? (pValue as object[])[2].ToString() : string.Empty;

            var _GridView = new GridView();
            GridViewColumn _Col_wCompCName = new GridViewColumn { Header = Lang.wComp, DisplayMemberBinding = new Binding("wCompCName") };
            GridViewColumn _Col_wCageCName = new GridViewColumn { Header = Lang.wComp, DisplayMemberBinding = new Binding("wCageCName") };
            GridViewColumn _Col_wCurrCode = new GridViewColumn { Header = Lang.global_txtCurrCode, DisplayMemberBinding = new Binding("wCurrCode") { Converter = new StatusToStrConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridViewColumn _Col_wBAmount = new GridViewColumn { Header = Lang.wBAmount_10k, DisplayMemberBinding = new Binding("wBAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wBChip_Win = new GridViewColumn { Header = Lang.global_txtChipWin, DisplayMemberBinding = new Binding("wBChip_Win") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wBChip_Store = new GridViewColumn { Header = Lang.typeChip_StoreC, DisplayMemberBinding = new Binding("wBChip_Store") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wBAmountHKD = new GridViewColumn { Header = Lang.txtToHKD, DisplayMemberBinding = new Binding("wBAmountHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            switch (_pPage) {
                case "PopCS_Amount":
                    //_GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wBChip_Win);
                    _GridView.Columns.Add(_Col_wBChip_Store);
                    _GridView.Columns.Add(_Col_wBAmount);

                    GetCreditControl_BAmountByCurrCodeRp _PopBAmountByCurrCodeRp =
                     __irepository.GetCreditControl_BAmountByCurrCode(new GetCreditControl_BAmountByCurrCodeRt() {
                         pAgentCodeIn = ((GetCreditControl_AmountByCurrCodeResult)_pRecord).wAgentCodeIn,
                         pCurrCode = ((GetCreditControl_AmountByCurrCodeResult)_pRecord).wCurrCode,
                         pLocation = _pLocation

                     });
                    if (((GetCreditControl_AmountByCurrCodeResult)_pRecord).wCurrCode != "HKD")
                        _GridView.Columns.Add(_Col_wBAmountHKD);
                    if (_PopBAmountByCurrCodeRp.msg == "OK") {
                        if (_PopBAmountByCurrCodeRp.wRecordCount > 0) {
                            CreatePopup(typeof(View.Popup.PopupCreditControlListView), "",
                            new PopupCreditControlListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_PopBAmountByCurrCodeRp.wLst),
                                pTitle = Lang.txtDetailInfo,
                                pAgentCodeIn = ((GetCreditControl_AmountByCurrCodeResult)_pRecord).wAgentCodeIn,

                                pCurrCode = ((GetCreditControl_AmountByCurrCodeResult)_pRecord).wCurrCode,
                                pLocation = _pLocation,
                                pPage = _pPage
                            },
                            true, ActionType.INSERT);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopBAmountByCurrCodeRp.msg);
                    }

                    break;


            }
        }

        //Cleanup Action

    }

    #endregion

}
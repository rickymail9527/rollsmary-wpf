using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;

namespace RollsMary.TeleBet.ViewModel.Popup {
    public class PopupSCMv3TelebetTranDtlTransferAllTranViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupSCMv3TelebetTranDtlTransferAllTranViewModel>(TypeKey);
        }

        private TelebetRepository __repository = new TelebetRepository();

        /// <summary>
        /// Initializes a new instance of the PopupRollingConfirmViewMode class.
        /// </summary>
        public PopupSCMv3TelebetTranDtlTransferAllTranViewModel() {
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPSCMV3TELEBETTRANDTLTRANSFERALLTRAN;
            //ModuleTitle = Lang.txtDetailInfo;
            TitleName = Lang.txtDetailInfo;

            base.Set_ViewModel();
        }

        public override void Preload() {
            SetGridView();
            LoadData();
            base.Preload();
        }

        private ObservableCollection<GetTelebetTranDtlTransferAllTranResult> __DataSet;
        public ObservableCollection<GetTelebetTranDtlTransferAllTranResult> DataSet { get { return __DataSet; } set { Set(() => DataSet, ref __DataSet, value); } }

        private GridView _DisplayView;
        public GridView DisplayView { get { return _DisplayView; } set { Set(() => DisplayView, ref _DisplayView, value); } }

        private async void LoadData() {
            IsBusy = true;
            try {

                GetTelebetTranDtlTransferAllTranRt _rt = new GetTelebetTranDtlTransferAllTranRt() {
                    pTelebetTranDtlRID = ParamIn.bRowID
                };

                GetTelebetTranDtlTransferAllTranRp _rp = await __repository.GetTelebetTranDtlTransferAllTranAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.msg == "OK" && _rp.wLst.Count() > 0) {
                        DataSet = new ObservableCollection<GetTelebetTranDtlTransferAllTranResult>(_rp.wLst);
                    } else {
                        if (DataSet != null) {
                            DataSet.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void SetGridView() {
            GridView _GridView = new GridView();

            GridViewColumn _Col_CrtTimestamp = new GridViewColumn { Header = Lang.wCurDateTime, DisplayMemberBinding = new Binding("CrtTimestamp") { StringFormat = ConstantString.STR_DATETIME } };
            GridViewColumn _Col_CageCName = new GridViewColumn { Header = Lang.wComp, DisplayMemberBinding = new Binding("CageCName") };
            GridViewColumn _Col_TransferName = new GridViewColumn { Header = Lang.wTranName, DisplayMemberBinding = new Binding("TransferName") };

            DataTemplate _dt = new DataTemplate();
            FrameworkElementFactory factory = new FrameworkElementFactory(typeof(TextBlock));
            factory.SetBinding(TextBlock.TextProperty, new Binding("TranType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.TranTypeLst.Options });//the second parameter should be bind
            factory.SetValue(TextBlock.ForegroundProperty, new Binding("TranType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.TranTypeLst.Options });
            _dt.VisualTree = factory;
            GridViewColumn _Col_TranType = new GridViewColumn { Header = Lang.wTranType, CellTemplate = _dt };

            GridViewColumn _Col_AgentCode = new GridViewColumn { Header = Lang.wAgentCode, CellTemplate = Application.Current.FindResource("Template_SUNERP_AgentCode") as DataTemplate };
            GridViewColumn _Col_AgentCName = new GridViewColumn { Header = Lang.wAgentCName, DisplayMemberBinding = new Binding("AgentCName") };
            GridViewColumn _Col_CustName = new GridViewColumn { Header = Lang.wCustName, DisplayMemberBinding = new Binding("CustName") };
            GridViewColumn _Col_CurrCode = new GridViewColumn { Header = Lang.wCurrCode, DisplayMemberBinding = new Binding("CurrCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridViewColumn _Col_Amount = new GridViewColumn { Header = Lang.global_txtAmount10k, DisplayMemberBinding = new Binding("Amount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = new Amount10kConvertor() } };
            GridViewColumn _Col_Penalty = new GridViewColumn { Header = Lang.txtPenaltyRtnAmount10k, DisplayMemberBinding = new Binding("Penalty") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = new Amount10kConvertor() } };
            GridViewColumn _Col_SubType = new GridViewColumn { Header = Lang.wTranType, DisplayMemberBinding = new Binding("SubType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.ChipStoreTypeLst.Options_ALL } };
            GridViewColumn _Col_RefNo = new GridViewColumn { Header = Lang.wRefNo, CellTemplate = Application.Current.FindResource("Template_IOURefNo") as DataTemplate };
            GridViewColumn _Col_Remark = new GridViewColumn { Header = Lang.wRemark, CellTemplate = Application.Current.FindResource("Template_SUNERP_Remark") as DataTemplate };
            GridViewColumn _Col_SysRemark = new GridViewColumn { Header = Lang.wInternalRemark, CellTemplate = Application.Current.FindResource("Template_SUNERP_SysRemark") as DataTemplate };

            GridViewColumn _Col_ServiceType = new GridViewColumn { Header = Lang.txtServiceType, DisplayMemberBinding = new Binding("TranType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.TelbAgentWalletTranTypeLst.Options } };
            GridViewColumn _Col_ActionType = new GridViewColumn { Header = Lang.wAction, DisplayMemberBinding = new Binding("ActionType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.TelbAgentWalletActionTypeLst.Options } };
            GridViewColumn _Col_CapitalType = new GridViewColumn { Header = Lang.txtCapitalType, DisplayMemberBinding = new Binding("CapitalType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.TelbAgentWalletCapitalTypeLst.Options } };
            GridViewColumn _Col_AmountPoint = new GridViewColumn { Header = Lang.wAmountPoint, DisplayMemberBinding = new Binding("Amount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = new Amount10kConvertor() } };
            GridViewColumn _Col_Ratio = new GridViewColumn { Header = Lang.txtProportion, DisplayMemberBinding = new Binding("Ratio") { StringFormat = ConstantString.STR_PERCENT_FORMAT_SHORT } };
            GridViewColumn _Col_UpdByCName = new GridViewColumn { Header = Lang.wUpdBy, DisplayMemberBinding = new Binding("UpdByCName") };

            GridViewColumn _Col_AdmissionID = new GridViewColumn { Header = Lang.txtSession, DisplayMemberBinding = new Binding("AdmissionID") };
            GridViewColumn _Col_FundInAgentCode = new GridViewColumn { Header = Lang.txtInAgentCodeIn, CellTemplate = Application.Current.FindResource("Template_SUNERP_PairAgentCode") as DataTemplate };
            GridViewColumn _Col_FundInAgentCName = new GridViewColumn { Header = Lang.txtInAgentCName, DisplayMemberBinding = new Binding("PairAgentCName") };
            GridViewColumn _Col_FundOutAgentCode = new GridViewColumn { Header = Lang.txtOutAgentCodeIn, CellTemplate = Application.Current.FindResource("Template_SUNERP_PairAgentCode") as DataTemplate };
            GridViewColumn _Col_FundOutAgentCName = new GridViewColumn { Header = Lang.txtOutAgentCName, DisplayMemberBinding = new Binding("PairAgentCName") };

            string _actionType = ParamIn.bType;
            string _isTelebetWalletTranExchange = ParamIn.bMsg;
            switch (_actionType) {
                case "FUND_IN":
                case "FUND_OUT_SUCCESS":
                    _GridView.Columns.Add(_Col_CrtTimestamp);
                    _GridView.Columns.Add(_Col_AgentCode);
                    _GridView.Columns.Add(_Col_ServiceType);
                    _GridView.Columns.Add(_Col_ActionType);
                    _GridView.Columns.Add(_Col_CapitalType);
                    _GridView.Columns.Add(_Col_CurrCode);
                    _GridView.Columns.Add(_Col_AmountPoint);
                    _GridView.Columns.Add(_Col_Ratio);
                    _GridView.Columns.Add(_Col_UpdByCName);
                    break;
                case "FUND_IN_REQUEST":
                    _GridView.Columns.Add(_Col_CrtTimestamp);
                    _GridView.Columns.Add(_Col_CageCName);
                    _GridView.Columns.Add(_Col_TransferName);
                    _GridView.Columns.Add(_Col_TranType);
                    _GridView.Columns.Add(_Col_AgentCode);
                    _GridView.Columns.Add(_Col_AgentCName);
                    _GridView.Columns.Add(_Col_CustName);
                    _GridView.Columns.Add(_Col_CurrCode);
                    _GridView.Columns.Add(_Col_Amount);
                    _GridView.Columns.Add(_Col_Penalty);
                    _GridView.Columns.Add(_Col_SubType);
                    _GridView.Columns.Add(_Col_RefNo);
                    _GridView.Columns.Add(_Col_Remark);
                    _GridView.Columns.Add(_Col_SysRemark);
                    break;
                case "TRANSFER_FUND_IN":
                    _GridView.Columns.Add(_Col_CrtTimestamp);
                    _GridView.Columns.Add(_Col_CageCName);
                    _GridView.Columns.Add(_Col_AgentCode);
                    _GridView.Columns.Add(_Col_AgentCName);
                    _GridView.Columns.Add(_Col_CurrCode);
                    _GridView.Columns.Add(_Col_AmountPoint);
                    _GridView.Columns.Add(_Col_Ratio);
                    _GridView.Columns.Add(_Col_AdmissionID);
                    _GridView.Columns.Add(_Col_FundOutAgentCode);
                    _GridView.Columns.Add(_Col_FundOutAgentCName);
                    _GridView.Columns.Add(_Col_UpdByCName);
                    break;
                case "TRANSFER_FUND_OUT":
                    _GridView.Columns.Add(_Col_CrtTimestamp);
                    _GridView.Columns.Add(_Col_CageCName);
                    _GridView.Columns.Add(_Col_AgentCode);
                    _GridView.Columns.Add(_Col_AgentCName);
                    _GridView.Columns.Add(_Col_CurrCode);
                    _GridView.Columns.Add(_Col_AmountPoint);
                    _GridView.Columns.Add(_Col_Ratio);
                    _GridView.Columns.Add(_Col_AdmissionID);
                    _GridView.Columns.Add(_Col_FundInAgentCode);
                    _GridView.Columns.Add(_Col_FundInAgentCName);
                    _GridView.Columns.Add(_Col_UpdByCName);
                    break;
                default:
                    break;

            }

            if (_actionType == "EXCHANGE" || _actionType == "ROLLBACK_EXCHANGE") {
                if (_isTelebetWalletTranExchange == "Y") {
                    _GridView.Columns.Add(_Col_CrtTimestamp);
                    _GridView.Columns.Add(_Col_AgentCode);
                    _GridView.Columns.Add(_Col_ServiceType);
                    _GridView.Columns.Add(_Col_ActionType);
                    _GridView.Columns.Add(_Col_CapitalType);
                    _GridView.Columns.Add(_Col_CurrCode);
                    _GridView.Columns.Add(_Col_AmountPoint);
                    _GridView.Columns.Add(_Col_Ratio);
                    _GridView.Columns.Add(_Col_UpdByCName);
                } else {
                    _GridView.Columns.Add(_Col_CrtTimestamp);
                    _GridView.Columns.Add(_Col_CageCName);
                    _GridView.Columns.Add(_Col_TransferName);
                    _GridView.Columns.Add(_Col_TranType);
                    _GridView.Columns.Add(_Col_AgentCode);
                    _GridView.Columns.Add(_Col_AgentCName);
                    _GridView.Columns.Add(_Col_CustName);
                    _GridView.Columns.Add(_Col_CurrCode);
                    _GridView.Columns.Add(_Col_Amount);
                    _GridView.Columns.Add(_Col_Penalty);
                    _GridView.Columns.Add(_Col_SubType);
                    _GridView.Columns.Add(_Col_RefNo);
                    _GridView.Columns.Add(_Col_Remark);
                    _GridView.Columns.Add(_Col_SysRemark);
                }
            }

            DisplayView = _GridView;
        }
    }
}

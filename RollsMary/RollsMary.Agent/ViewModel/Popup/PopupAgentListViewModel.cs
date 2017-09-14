using GalaSoft.MvvmLight.CommandWpf;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;

namespace RollsMary.Agent.ViewModel.Popup {

    public class PopupAgentListViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupAgentListViewModel>(TypeKey);
        }

        private AgentRepository __repository = new AgentRepository();
        private Share.Helper.Converters.Amount10kConvertor __converter_10K = new Share.Helper.Converters.Amount10kConvertor();

        public PopupAgentListViewModel() {
            PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param));

        }
        public RelayCommand<object> PopPageCommand { get; private set; }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPLIST;
            ModuleTitle = "";
            TitleName = "";

            base.Set_ViewModel();
        }

        public override void Preload() {

            if (ParamIn != null) {
                DisplayView = ((PopupAgentListModel)ParamIn).pView;
                DataSet = ((PopupAgentListModel)ParamIn).pDataSet;
                DataSet_Summary = ((PopupAgentListModel)ParamIn).pDataSet_Summary;
                ModuleTitle = ((PopupAgentListModel)ParamIn).pTitle;
                TitleName = ((PopupAgentListModel)ParamIn).pTitle;
                Title = ((PopupAgentListModel)ParamIn).pTitle;
                RecordCount = DataSet.Count;
            }

            Set_CommandEnable(CommandLst.ExportCommand, false);//應為PUPUPLIST這funcitonCd已經有地方用到，而這個界面不需要匯出
            base.Preload();
        }

        private GridView __DisplayView;
        public GridView DisplayView { get { return __DisplayView; } set { Set(() => DisplayView, ref __DisplayView, value); } }

        private List<object> __DataSet;
        public List<object> DataSet { get { return __DataSet; } set { Set(() => DataSet, ref __DataSet, value); } }

        private List<PopupAgentList_Summary> __DataSet_Summary;
        public List<PopupAgentList_Summary> DataSet_Summary { get { return __DataSet_Summary; } set { Set(() => DataSet_Summary, ref __DataSet_Summary, value); } }

        private string _Title;
        public string Title { get { return _Title; } set { Set(() => Title, ref _Title, value); } }

        private int __RecordCount = 0;
        public int RecordCount { get { return __RecordCount; } set { Set(() => RecordCount, ref __RecordCount, value); } }

        private string _StrExtend;
        public string StrExtend {
            get { return _StrExtend; }
            set {
                Set(() => StrExtend, ref _StrExtend, value);
                if (string.IsNullOrEmpty(_StrExtend)) {
                    Set_CommandEnable(CommandLst.ExportCommand, false);
                }
            }
        }

        private void Sample() {

            /*
			var gridview = new GridView();
			gridview.Columns.Add(new GridViewColumn { Header = Lang.wComp, DisplayMemberBinding = new Binding("wCompName") });
			gridview.Columns.Add(new GridViewColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCode") as DataTemplate });
			gridview.Columns.Add(new GridViewColumn { Header = Lang.global_txtCName, DisplayMemberBinding = new Binding("wAgentCName") });
			gridview.Columns.Add(new GridViewColumn { Header = Lang.txtIOUTime, DisplayMemberBinding = new Binding("wCheckOutDateTime") { StringFormat = Share.Global.Constants.ConstantString.STR_DATETIME } });
			gridview.Columns.Add(new GridViewColumn { Header = Lang.global_txtBorrower, DisplayMemberBinding = new Binding("wBorrower") });
			gridview.Columns.Add(new GridViewColumn { Header = Lang.wRefNo, DisplayMemberBinding = new Binding("wRefNo") });
			gridview.Columns.Add(new GridViewColumn { Header = Lang.global_txtTypeCode, DisplayMemberBinding = new Binding("wIOUType") { Converter = new Share.Helper.Converters.StatusToStrConverter(), ConverterParameter = Share.Global.OptionLst.IOUTypeLst.Options } });
			gridview.Columns.Add(new GridViewColumn { Header = Lang.wPendingAmount, DisplayMemberBinding = new Binding("wOutstanding") { StringFormat = Share.Global.Constants.ConstantString.STR_AMT_FORMAT, Converter = new Share.Helper.Converters.Amount10kConvertor() } });
			gridview.Columns.Add(new GridViewColumn { Header = Lang.wPendingAmount, DisplayMemberBinding = new Binding("wRealDeduction") { StringFormat = Share.Global.Constants.ConstantString.STR_AMT_FORMAT, Converter = new Share.Helper.Converters.Amount10kConvertor() } });
			gridview.Columns.Add(new GridViewColumn { Header = Lang.wPendingAmount, DisplayMemberBinding = new Binding("wRealOutStanding") { StringFormat = Share.Global.Constants.ConstantString.STR_AMT_FORMAT, Converter = new Share.Helper.Converters.Amount10kConvertor() } });
			gridview.Columns.Add(new GridViewColumn { Header = Lang.wRemark, CellTemplate = Application.Current.FindResource("Template_Remark") as DataTemplate });
			gridview.Columns.Add(new GridViewColumn { Header = Lang.txtNumOfDay, DisplayMemberBinding = new Binding("wCreditDay") });
			gridview.Columns.Add(new GridViewColumn { Header = Lang.wDaysPassed, DisplayMemberBinding = new Binding("wDaysPassed") });
			gridview.Columns.Add(new GridViewColumn { Header = Lang.wUpdBy, DisplayMemberBinding = new Binding("wUpdBy") });

			CreatePopup_List(new PopupListModel() {
				pView = gridview,
				pDataSet = new List<object>(DataSet),
				pTitle = Lang.txtDetailInfo
			});
			*/
        }

        private void Pop_Page(object pValue) {
            string _pPage = (pValue as object[])[0].ToString();
            string _pValue = (pValue as object[]).Count() > 1 ? (pValue as object[])[1].ToString() : "";
            object _pRecord = (pValue as object[]).Count() > 2 ? (pValue as object[])[2] : null;


            #region Define GridViewColumn

            var _GridView = new GridView();

            // Template
            //裏面綁定的是wAgentCode_Display 
            GridViewColumn _Col_wAgentCode = new GridViewColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCode") as DataTemplate };
            //裏面綁定的是wAgentCode 
            GridViewColumn _Col_wAgentCode_wAgentCode = new GridViewColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCode_wAgentCode") as DataTemplate };
            GridViewColumn _Col_wRefNo = new GridViewColumn { Header = Lang.wRefNo, CellTemplate = Application.Current.FindResource("Template_IOURefNo") as DataTemplate };
            GridViewColumn _Col_wRemark = new GridViewColumn { Header = Lang.wRemark, CellTemplate = Application.Current.FindResource("Template_Remark") as DataTemplate };

            GridViewColumn _Col_wSolution = new GridViewColumn { Header = Lang.wSolution, CellTemplate = Application.Current.FindResource("Template_PaymentSolution_wSolution") as DataTemplate };
            GridViewColumn _Col_wLabel = new GridViewColumn { Header = Lang.wLabel, CellTemplate = Application.Current.FindResource("Template_PaymentSolution_wLabel") as DataTemplate };

            //還款方案 Popup
            GridViewColumn _Col_wDate = new GridViewColumn { Header = Lang.global_txtInputDate, DisplayMemberBinding = new Binding("wDate") { StringFormat = ConstantString.STR_DATE } };
            GridViewColumn _Col_wIOUOverdue = new GridViewColumn { Header = Lang.wIOUOutstandingExpire, DisplayMemberBinding = new Binding("wIOUOverdue") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wPenalty = new GridViewColumn { Header = Lang.wPenalty, DisplayMemberBinding = new Binding("wPenalty") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wIOUOutstanding = new GridViewColumn { Header = Lang.wIOUOutstanding, DisplayMemberBinding = new Binding("wIOUOutstanding") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wIOUOutstandingF = new GridViewColumn { Header = Lang.wIOUOutstandingF, DisplayMemberBinding = new Binding("wIOUOutstandingF") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wIOUOutstandingY = new GridViewColumn { Header = Lang.wIOUOutstandingY, DisplayMemberBinding = new Binding("wIOUOutstandingY") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wIOUOutstadningTTL = new GridViewColumn { Header = Lang.wTotMarkerOutstandingAmt, DisplayMemberBinding = new Binding("wIOUOutstadningTTL") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wUpdByCName = new GridViewColumn { Header = Lang.wUpdBy, DisplayMemberBinding = new Binding("wUpdByCName") };

            #endregion

            #region Grid Template
            switch (_pPage) {
                case "PopPaymentMethodDtl":
                    _GridView.Columns.Add(_Col_wDate);
                    _GridView.Columns.Add(_Col_wIOUOverdue);
                    _GridView.Columns.Add(_Col_wPenalty);
                    _GridView.Columns.Add(_Col_wIOUOutstanding);
                    _GridView.Columns.Add(_Col_wIOUOutstandingF);
                    _GridView.Columns.Add(_Col_wIOUOutstandingY);
                    _GridView.Columns.Add(_Col_wIOUOutstadningTTL);
                    _GridView.Columns.Add(_Col_wSolution);
                    _GridView.Columns.Add(_Col_wLabel);
                    _GridView.Columns.Add(_Col_wUpdByCName);

                    break;
            }
            #endregion

            switch (_pPage) {
                case "PopPaymentMethodDtl":
                    #region "PopPaymentMethodDtl"
                    GetAgentSummary_PaymentSolutionDtlRp _agentSummary_PaymentSolutionDtlRp =
                        __repository.GetAgentSummary_PaymentSolutionDtl(new GetAgentSummary_PaymentSolutionDtlRt() {
                            pAgentCodeIn = _pValue
                        });
                    if (_agentSummary_PaymentSolutionDtlRp.msg == "OK") {
                        if (_agentSummary_PaymentSolutionDtlRp.wLst.Count() > 0) {
                            CreatePopup_List(new PopupListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_agentSummary_PaymentSolutionDtlRp.wLst),
                                pTitle = Lang.txtDetailInfo
                            });
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _agentSummary_PaymentSolutionDtlRp.msg);
                    }

                    #endregion
                    break;

            }
        }

    }
}
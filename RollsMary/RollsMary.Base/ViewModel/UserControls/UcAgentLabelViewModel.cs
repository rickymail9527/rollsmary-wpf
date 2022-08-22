using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;

namespace RollsMary.Base.ViewModel.UserControls {
    public class UcAgentLabelViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcAgentLabelViewModel>(TypeKey);
        }

        private BaseRepository __repository = new BaseRepository();
        private Share.Helper.Converters.Amount10kConvertor __converter_10K = new Share.Helper.Converters.Amount10kConvertor();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UCAGENTLABEL";
            ModuleTitle = "Uc Agent Label";
        }

        public UcAgentLabelViewModel() {
            PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param));
        }

        public RelayCommand<object> PopPageCommand { get; private set; }


        private string __wType = "AGENTSUMMARY";
        public string wType { get { return __wType; } set { Set(() => wType, ref __wType, value); } }

        private string __wLang = "zh-TW";
        public string wLang { get { return __wLang; } set { Set(() => wLang, ref __wLang, value); GetAgentLabel(); } }

        private string __wAgentCodeIn = "";
        public string wAgentCodeIn {
            get { return __wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref __wAgentCodeIn, value);
                GetAgentLabel();
            }
        }

        private ObservableCollection<GetAgentLabelResult> __AgentLabelList;
        public ObservableCollection<GetAgentLabelResult> AgentLabelList { get { return __AgentLabelList; } set { Set(() => AgentLabelList, ref __AgentLabelList, value); } }

        private async void GetAgentLabel() {
            if (!string.IsNullOrEmpty(wAgentCodeIn) && !string.IsNullOrEmpty(wType) && !string.IsNullOrEmpty(wLang)) {

                GetAgentLabelRp _u = await __repository.GetAgentLabelAsync(new GetAgentLabelRt() { pAgentCodeIn = wAgentCodeIn, pType = wType, pLang = wLang, pDept = LoginInfo.wDept });
                AgentLabelList = null;

                if (_u.wRecordCount > 0) {
                    if (LoginInfo.wDept == "HOUSEKEEPER") {
                        AgentLabelList = new ObservableCollection<GetAgentLabelResult>(_u.wLst);
                    } else {
                        AgentLabelList = new ObservableCollection<GetAgentLabelResult>(_u.wLst.Where(s => s.wLabel != "DENY_CONTACT"));
                    }
                } else {
                    AgentLabelList = null;
                }
            }
        }

        private void Pop_Page(object pValue) {
            string _pPage = (pValue as object[])[0].ToString();

            #region Define GridViewColumn

            var _GridView = new GridView();

            // Template
            //裏面綁定的是wAgentCode_Display
            GridViewColumn _Col_wAgentCode = new GridViewColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCode") as DataTemplate };
            GridViewColumn _Col_wRefNo = new GridViewColumn { Header = Lang.wRefNo, CellTemplate = Application.Current.FindResource("Template_IOURefNo") as DataTemplate };
            GridViewColumn _Col_wRemark = new GridViewColumn { Header = Lang.wRemark, CellTemplate = Application.Current.FindResource("Template_Remark") as DataTemplate };

            // Text
            GridViewColumn _Col_wCompName = new GridViewColumn { Header = Lang.wComp, DisplayMemberBinding = new Binding("wCompName") };
            GridViewColumn _Col_wCageCName = new GridViewColumn { Header = Lang.wComp, DisplayMemberBinding = new Binding("wCageCName") };
            GridViewColumn _Col_wAgentCName = new GridViewColumn { Header = Lang.global_txtCName, DisplayMemberBinding = new Binding("wAgentCName") };
            GridViewColumn _Col_wBorrower = new GridViewColumn { Header = Lang.global_txtBorrower, DisplayMemberBinding = new Binding("wBorrower") };
            GridViewColumn _Col_wCreditDay = new GridViewColumn { Header = Lang.txtNumOfDay, DisplayMemberBinding = new Binding("wCreditDay") };
            GridViewColumn _Col_wDaysPassed = new GridViewColumn { Header = Lang.wDaysPassed, DisplayMemberBinding = new Binding("wDaysPassed") };
            GridViewColumn _Col_wUpdBy = new GridViewColumn { Header = Lang.wUpdBy, DisplayMemberBinding = new Binding("wUpdBy") };
            GridViewColumn _Col_wHoldYearMth = new GridViewColumn { Header = Lang.wHoldYearMth, DisplayMemberBinding = new Binding("wHoldYearMth") };

            //DateTime
            GridViewColumn _Col_wCheckOutDateTime = new GridViewColumn { Header = Lang.txtIOUTime, DisplayMemberBinding = new Binding("wCheckOutDateTime") { StringFormat = ConstantString.STR_DATETIME } };

            // Amount
            GridViewColumn _Col_wAmount = new GridViewColumn { Header = Lang.txtIOU10k, DisplayMemberBinding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wPendingAmount = new GridViewColumn { Header = Lang.wPendingAmount, DisplayMemberBinding = new Binding("wOutstanding") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };


            #endregion Define GridViewColumn

            switch (_pPage) {
                case "MARKERHOLDCOMM":
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_wCheckOutDateTime);
                    _GridView.Columns.Add(_Col_wHoldYearMth);
                    _GridView.Columns.Add(_Col_wBorrower);
                    _GridView.Columns.Add(_Col_wRefNo);
                    _GridView.Columns.Add(_Col_wAmount);
                    _GridView.Columns.Add(_Col_wPendingAmount);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wCreditDay);
                    _GridView.Columns.Add(_Col_wDaysPassed);
                    _GridView.Columns.Add(_Col_wUpdBy);
                    break;
                case "MARKERTIMELY":
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_wCheckOutDateTime);
                    _GridView.Columns.Add(_Col_wBorrower);
                    _GridView.Columns.Add(_Col_wRefNo);
                    _GridView.Columns.Add(_Col_wAmount);
                    _GridView.Columns.Add(_Col_wPendingAmount);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wCreditDay);
                    _GridView.Columns.Add(_Col_wDaysPassed);
                    _GridView.Columns.Add(_Col_wUpdBy);
                    break;
            }

            switch (_pPage) {
                case "MARKERHOLDCOMM":

                    ObservableCollection<GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommResult> _u = new ObservableCollection<GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommResult>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldComm(wAgentCodeIn, 'N', "ALL", "H_M", "HKD").wLst);

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(_u),
                        pTitle = Lang.txtDetailInfo,
                        pDataSet_Summary = new List<PopupList_Summary>() { new PopupList_Summary() { Title = Lang.wTotMarkerOutstandingAmt, Value = string.Format(ConstantString.STR_NUM_FORMAT, new Share.Helper.Converters.Amount10kConvertor().Convert(_u.Sum(s => s.wOutstanding), null, null, null)) } }
                    });
                    break;
                case "MARKERTIMELY":

                    ObservableCollection<GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommResult> _u_t = new ObservableCollection<GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommResult>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldComm(wAgentCodeIn, 'N', "ALL", "TY", "HKD").wLst);

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(_u_t),
                        pTitle = Lang.txtDetailInfo,
                        pDataSet_Summary = new List<PopupList_Summary>() { new PopupList_Summary() { Title = Lang.wTotMarkerOutstandingAmt, Value = string.Format(ConstantString.STR_NUM_FORMAT, new Share.Helper.Converters.Amount10kConvertor().Convert(_u_t.Sum(s => s.wOutstanding), null, null, null)) } }
                    });
                    break;

            }
        }

        private GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommRp Call_GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldComm(string pAgentCodeIn, char pIsUpAgent, string pType, string pMode, string pCurrCode) {
            return GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldComm(new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommRt() {
                pAgentCodeIn = pAgentCodeIn,
                pIsUpAgent = pIsUpAgent,
                pType = pType,
                pMode = pMode,
                pCurrCode = pCurrCode

            });
        }


    }
}
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.UserControls {
    public class UcTeamMemberListViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            /*****一定要加***********************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcTeamMemberListViewModel>(TypeKey);
            /************************************************/
        }


        private BaseRepository __repository = new BaseRepository();


        public UcTeamMemberListViewModel() {


            //ShowFilterCommand = new RelayCommand(ShowFilter);


        }

        private string _wTitle;
        public string wTitle {
            get { return _wTitle; }
            set {
                Set(() => wTitle, ref _wTitle, value);

            }
        }



        private GetMDTeamAnalysisRt _GetMDTeamAnalysisRt;
        public GetMDTeamAnalysisRt GetMDTeamAnalysisRt {
            get { return _GetMDTeamAnalysisRt; }
            set {
                Set(() => GetMDTeamAnalysisRt, ref _GetMDTeamAnalysisRt, value);
                Loadata(_GetMDTeamAnalysisRt);
            }
        }


        private List<GetMDTeamAnalysisResult> _GetMDTeamAnalysisLst;
        public List<GetMDTeamAnalysisResult> GetMDTeamAnalysisLst {
            get { return _GetMDTeamAnalysisLst; }
            set {
                Set(() => GetMDTeamAnalysisLst, ref _GetMDTeamAnalysisLst, value);

            }
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCCAPTIALROLLDTL;

            base.Set_ViewModel();
        }


        public override void Preload() {

            //if (ParamIn.bData != null) {
            //    wTranNo = ParamIn.bData as string;
            //}

            base.Preload();
        }

        private string _pYearMth;
        public string pYearMth {
            get { return _pYearMth; }
            set {
                Set(() => pYearMth, ref _pYearMth, value);

            }
        }

        private string __HideColumns = AgentCol;

        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        private static string AgentCol = "2,7,9";
        private static string PlayerCol = "3,6,8,14";
        private static Dictionary<string, string> _colDict = new Dictionary<string, string>() { //Target name, Column index
            { "wTargetRollingAgentCnt", "15" },
            { "wTargetMarkerAgentCnt", "16" },
            { "wTargetOperateAgentCnt", "17" },
            { "wTargetCNYAgentCnt", "18" },
            { "wTargetAandBAgentCnt", "19" },
            { "wTargetTotalRollingTelAgentCnt", "20" },
            { "wTargetTotalTelebetAgentCnt", "21" },
            { "wTargetTotalRolling", "22" },
            { "wTargetTotalRollingTel", "23" },
            { "wTargetTotalRollingTelebet", "24" },
            { "wTargetAreaMacau", "25" },
            { "wTargetAreaPhilippines", "26" },
            { "wTargetAreaKorea", "27" },
            { "wTargetAreaVietnam", "28" },
            { "wTargetAreaAustralia", "29" }
        };


        private string __teamGroupID;

        public string TeamGroupID {
            get { return __teamGroupID; }
            set {
                Set(() => TeamGroupID, ref __teamGroupID, value);
            }
        }


        private async void Loadata(GetMDTeamAnalysisRt pRt) {

            wTitle = Lang.txtMemberList;
            pYearMth = pRt.pYearMth;

            try {
                this.IsBusy = true;
                GetMDTeamAnalysisRp _u = await __repository.GetMDTeamAnalysis(pRt);

                if (_u.msg == "OK") {
                    if (_u.wLst != null && _u.wRecordCount > 0) {

                        wTitle = wTitle + " (" + (_u.wRecordCount - 1).ToString() + ")";
                        GetMDTeamAnalysisLst = _u.wLst.ToList();

                    } else {

                        ShowMessage(DialogType.Information, Lang.txtNoData);
                    }
                }
                RemoveColumns();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            } finally {
                this.IsBusy = false;
            }


        }

        private ICommand __getMDTeamContact;
        public ICommand getMDTeamContact {
            get {
                if (__getMDTeamContact == null)
                    __getMDTeamContact = new RelayCommand<object>((param) => GetMDTeamContact(param));

                return __getMDTeamContact;
            }
        }

        private async void GetMDTeamContact(object pRecord) {
            GetMDTeamAnalysisResult _pResult = ((GetMDTeamAnalysisResult)pRecord);

            long? _wUsrRid = _pResult.wUsrRID;

            try {
                this.IsBusy = true;

                GetMDTeamContactRt _rt = new GetMDTeamContactRt() {
                    pUsrRid = _wUsrRid,
                    pYearMth = pYearMth
                };

                GetMDTeamContactRp _u = await __repository.GetMDTeamContact(_rt);

                if (_u.msg == "OK") {
                    if (_u.wLst != null && _u.wRecordCount > 0) {

                        //wTitle = wTitle + " (" + (_u.wRecordCount - 1).ToString() + ")";
                        //GetMDTeamContactLst = _u.wLst.ToList();

                        var gridview = new GridView();
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCode") as DataTemplate });
                        //gridview.Columns.Add(new GridViewColumn { Header = Lang.mAgentCode, DisplayMemberBinding = new Binding("wAgentCode_Display") });
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.txtQueryDepartment, DisplayMemberBinding = new Binding("wDeptCName") });
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.txtTeamName, DisplayMemberBinding = new Binding("wName") });
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.wContactPersonCName, DisplayMemberBinding = new Binding("wCName") });
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.wContactMethod, DisplayMemberBinding = new Binding("wContactMethod") { Converter = new Share.Helper.Converters.OptionConverter(), ConverterParameter = Share.Global.OptionLst.AgentContactMethodLst.Options } });
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.global_GroupBy, DisplayMemberBinding = new Binding("wContactCategory") { Converter = new Share.Helper.Converters.OptionConverter(), ConverterParameter = Share.Global.OptionLst.AgentContactCategoryLst.OptionsWithContactTran } });
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.wContactDate, DisplayMemberBinding = new Binding("wContactDateTime") });
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.global_txtTelNo, DisplayMemberBinding = new Binding("wContactNumber") });
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.txtCurrency, DisplayMemberBinding = new Binding("wCurrCode") { Converter = new Share.Helper.Converters.OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } });
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.txtExpenseAmt, DisplayMemberBinding = new Binding("wExpenseAmt") });
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.txtPreparation, DisplayMemberBinding = new Binding("wContactContent") });
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.txtResult, DisplayMemberBinding = new Binding("wRemark") });

                        CreatePopup_List(new PopupListModel() {
                            pView = gridview,
                            pDataSet = new List<object>(_u.wLst),
                            pTitle = Lang.txtDetailInfo
                        });
                    } else {
                        ShowMessage(DialogType.Information, Lang.txtNoData);
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        private void RemoveColumns() {
            string _columnToBeDeleted;

            _columnToBeDeleted = TeamGroupID == "AGENT" ? AgentCol : PlayerCol;

            if (GetMDTeamAnalysisLst != null || GetMDTeamAnalysisLst.Count() > 0) {
                GetMDTeamAnalysisResult _targetItem = GetMDTeamAnalysisLst.Where(s => s.wUsrRID == 0).FirstOrDefault(); // Get Target
                foreach (var _item in _colDict) {
                    decimal _targetValue = Convert.ToDecimal(_targetItem.GetType().GetProperty(_item.Key).GetValue(_targetItem, null));
                    if (_targetValue <= 0)
                        _columnToBeDeleted += "," + _item.Value;
                }
            } else {
                //_colDict,HideColumns
                foreach (var _item in _colDict) {
                    _columnToBeDeleted += "," + _item.Value;
                }
            }
            HideColumns = _columnToBeDeleted;
        }
    }
}

using DevExpress.Xpf.Grid;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;

namespace RollsMary.Base.ViewModel.Popup {

    public class PopupDevGridViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupDevGridViewModel>(TypeKey);
        }

        public Service.BaseRepository _repository = new Service.BaseRepository();
        public PopupDevGridViewModel() {

        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPDEVGRID;
            ModuleTitle = "";
            TitleName = "";

            base.Set_ViewModel();
        }

        public override void Preload() {

            if (ParamIn != null) {

                foreach (var item in ((PopupDevGridModel)ParamIn).pCol) {
                    item.CellStyle = null;
                }

                //DisplayView = ((PopupDevGridModel)ParamIn).pView;
                DisplayColumns = ((PopupDevGridModel)ParamIn).pCol;
                DataSet = ((PopupDevGridModel)ParamIn).pDataSet;
                DataSet_Summary = ((PopupDevGridModel)ParamIn).pDataSet_Summary;
                ModuleTitle = ((PopupDevGridModel)ParamIn).pTitle;
                TitleName = ((PopupDevGridModel)ParamIn).pTitle;
                Title = ((PopupDevGridModel)ParamIn).pTitle;
                StrExtend = ((PopupDevGridModel)ParamIn).pStrExtend;

                KeyFieldName = ((PopupDevGridModel)ParamIn).pKeyFieldName;
                ParentFieldName = ((PopupDevGridModel)ParamIn).pParentFieldName;

                RecordCount = DataSet.Count;
            }

            base.Preload();
        }

        private ObservableCollection<GridColumn> __DisplayColumns;

        public ObservableCollection<GridColumn> DisplayColumns { get { return __DisplayColumns; } set { Set(() => DisplayColumns, ref __DisplayColumns, value); } }

        private GridView __DisplayView;
        public GridView DisplayView { get { return __DisplayView; } set { Set(() => DisplayView, ref __DisplayView, value); } }

        private List<object> __DataSet;
        public List<object> DataSet { get { return __DataSet; } set { Set(() => DataSet, ref __DataSet, value); } }

        private List<PopupList_Summary> __DataSet_Summary;
        public List<PopupList_Summary> DataSet_Summary { get { return __DataSet_Summary; } set { Set(() => DataSet_Summary, ref __DataSet_Summary, value); } }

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

        private string _KeyFieldName;
        public string KeyFieldName { get { return _KeyFieldName; } set { Set(() => KeyFieldName, ref _KeyFieldName, value); } }

        private string _ParentFieldName;
        public string ParentFieldName { get { return _ParentFieldName; } set { Set(() => ParentFieldName, ref _ParentFieldName, value); } }

        #region Command
        public override void Run_ExportCommand() {
            ExcelReport();
            base.Run_ExportCommand();
        }
        #endregion

        private void Sample() {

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
        }

        private void ExcelReport() {

            if (!string.IsNullOrEmpty(StrExtend)) {
                Call_ExcelExport(StrExtend, base.FunctionCd);
            }
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            try {
                GenBaseAccessTokenRp _rp = await _repository.GenBaseAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetBaseExcelExportRp _grp = await _repository.GetBaseExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            }
        }

    }
}
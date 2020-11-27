using GalaSoft.MvvmLight.CommandWpf;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Text.RegularExpressions;
using System.Windows.Controls;

namespace RollsMary.Agent.ViewModel.Popup {

    public class PopupAgentPrintCardViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupAgentPrintCardViewModel>(TypeKey);
        }

        public PopupAgentPrintCardViewModel() {
            PopPageCommand = new RelayCommand<object>((param) => Base_Pop_Page(param));

        }
        public RelayCommand<object> PopPageCommand { get; private set; }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPAGENTPRINTCARD;
            ModuleTitle = Lang.global_txtCardPrint;
            TitleName = Lang.global_txtCardPrint;

            base.Set_ViewModel();
        }

        public override void Preload() {

            if (ParamIn != null) {
                DisplayView = ((PopupAgentPrintCardModel)ParamIn).pView;
                DataSet = ((PopupAgentPrintCardModel)ParamIn).pDataSet;
                Title = ((PopupAgentPrintCardModel)ParamIn).pTitle;
                CardNo = ((PopupAgentPrintCardModel)ParamIn).pCardNo;
                CardName = ((PopupAgentPrintCardModel)ParamIn).pCardName;
                AgentCodeIn = ((PopupAgentPrintCardModel)ParamIn).pAgentCodeIn;
            }

            Set_CommandEnable(CommandLst.ExportCommand, false);//應為PUPUPLIST這funcitonCd已經有地方用到，而這個界面不需要匯出
            base.Preload();
        }

        private GridView __DisplayView;
        public GridView DisplayView { get { return __DisplayView; } set { Set(() => DisplayView, ref __DisplayView, value); } }

        private List<object> __DataSet;
        public List<object> DataSet { get { return __DataSet; } set { Set(() => DataSet, ref __DataSet, value); } }

        private string _Title;
        public string Title { get { return _Title; } set { Set(() => Title, ref _Title, value); } }

        private string _CardNo;
        public string CardNo { get { return _CardNo; } set { Set(() => CardNo, ref _CardNo, value); } }

        private string _CardName;
        public string CardName { get { return _CardName; } set { Set(() => CardName, ref _CardName, value); } }

        private string _AgentCodeIn;
        public string AgentCodeIn { get { return _AgentCodeIn; } set { Set(() => AgentCodeIn, ref _AgentCodeIn, value); } }


        public override bool Before_SaveCommand() {
            Regex _noNumber = new Regex("[a-zA-Z]+");
            Regex _codeIn = new Regex("[a-zA-Z0-9]+");
            if (string.IsNullOrEmpty(_CardName) || string.IsNullOrEmpty(_AgentCodeIn)) {
                ShowMessage(DialogType.Error, Lang.global_msgMissData + ": " + Lang.global_txtCardName + ", " + Lang.global_txtCardAgentCodeIn);
                return false;
            }
            if (!_noNumber.IsMatch(_CardName)) {
                ShowMessage(DialogType.Error, Lang.global_msgErrFormatInvalid + ": " + Lang.msgCardNameEnglishOnly);
                return false;
            }
            if (!_codeIn.IsMatch(_AgentCodeIn)) {
                ShowMessage(DialogType.Error, Lang.global_msgErrFormatInvalid + ": " + Lang.msgAgentCodeEngAndNumOnly);
                return false;
            }
            return base.Before_SaveCommand();
        }
        public override void Run_SaveCommand() {
            using (var _ecpProcess = new EntrustCardPrinterProcess()) {
                try {
                    _ecpProcess.ActionEmboss(new CardPrinterOptions() {
                        PrinterName = "XPS Card Printer",
                        AgentCode = AgentCodeIn,
                        AgentName = CardName,
                        CardNumber = string.Format("{0:#### #### #### ####}", Int64.Parse(CardNo)),
                    });
                } catch (Exception) {
                    ShowMessage(DialogType.Error, Lang.global_msgFail);
                }
            }
            base.Run_SaveCommand();
            Run_CloseCommand();
        }

    }
}
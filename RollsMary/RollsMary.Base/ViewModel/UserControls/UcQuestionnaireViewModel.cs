using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;
using System.Windows;

namespace RollsMary.Base.ViewModel.UserControls {
    public class UcQuestionnaireViewModel : ViewModelBase, IShortItemList {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcQuestionnaireViewModel>(TypeKey);
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCQUE;
            ModuleTitle = "Uc Que";

            base.Set_ViewModel();
        }

        #region Setting
        private bool __isShowQList = false;

        public bool IsShowQList {
            get { return __isShowQList; }
            set {
                Set(() => IsShowQList, ref __isShowQList, value);
                RaisePropertyChanged("VisQListBox");
            }
        }
        #endregion

        #region Visibility
        public Visibility VisQListBox {
            get {
                return IsShowQList ? Visibility.Visible : Visibility.Collapsed;
            }
        }
        #endregion

        #region getters and setters
        private string __txtQ1Text = "";
        public string txtQ1Text { get { return __txtQ1Text; } set { Set(() => txtQ1Text, ref __txtQ1Text, value); } }

        private string __txtQ1TextEng = "";
        public string txtQ1TextEng { get { return __txtQ1TextEng; } set { Set(() => txtQ1TextEng, ref __txtQ1TextEng, value); } }

        private string __txtQ2Text = "";
        public string txtQ2Text { get { return __txtQ2Text; } set { Set(() => txtQ2Text, ref __txtQ2Text, value); } }

        private string __txtQ3Text = "";
        public string txtQ3Text { get { return __txtQ3Text; } set { Set(() => txtQ3Text, ref __txtQ3Text, value); } }

        private string __txtQ4Text = "";
        public string txtQ4Text { get { return __txtQ4Text; } set { Set(() => txtQ4Text, ref __txtQ4Text, value); } }

        private string __txtQ5Text = "";
        public string txtQ5Text { get { return __txtQ5Text; } set { Set(() => txtQ5Text, ref __txtQ5Text, value); } }

        private long __wVersion = 1;
        public long wVersion {
            get { return __wVersion; }
            set {
                Set(() => wVersion, ref __wVersion, value);
            }
        }

        public List<Option> QuestionnaireVersionResult {
            get {
                return Share.Global.OptionLst.QuestionnaireVersionLst.Options;
            }
        }

        private Option __selectedVersion;
        public Option SelectedVersion {
            get { return __selectedVersion; }
            set {
                Set(() => SelectedVersion, ref __selectedVersion, value);
                if (__selectedVersion != null) {
                    LoadQuestionList();
                }
            }
        }


        private SelectionList<Option> __queQ1AnsList;
        public SelectionList<Option> QueQ1AnsList {
            get {
                return __queQ1AnsList;
            }
            set {
                Set(() => QueQ1AnsList, ref __queQ1AnsList, value);
            }
        }

        private SelectionList<Option> __queQ2AnsList;
        public SelectionList<Option> QueQ2AnsList {
            get {
                return __queQ2AnsList;
            }
            set {
                Set(() => QueQ2AnsList, ref __queQ2AnsList, value);
            }
        }

        private SelectionList<Option> __queQ3AnsList;
        public SelectionList<Option> QueQ3AnsList {
            get {
                return __queQ3AnsList;
            }
            set {
                Set(() => QueQ3AnsList, ref __queQ3AnsList, value);
            }
        }

        private SelectionList<Option> __queQ4AnsList;
        public SelectionList<Option> QueQ4AnsList {
            get {
                return __queQ4AnsList;
            }
            set {
                Set(() => QueQ4AnsList, ref __queQ4AnsList, value);
            }
        }

        private SelectionList<Option> __queQ5AnsList;
        public SelectionList<Option> QueQ5AnsList {
            get {
                return __queQ5AnsList;
            }
            set {
                Set(() => QueQ5AnsList, ref __queQ5AnsList, value);
            }
        }
        #endregion

        #region public function
        public List<ShortSearchPanelItemModel> ToShortItem() {
            List<ShortSearchPanelItemModel> _lst = new List<ShortSearchPanelItemModel>();
            if (SelectedVersion != null) {
                _lst.Add(new ShortSearchPanelItemModel() { ItemTitle = SelectedVersion.Title, ItemValue = SelectedVersion.Key });
            }

            return _lst;
        }


        #endregion

        #region private function
        private void LoadQuestionList() {
            List<Option> _qNameList = Func.Get_ValueSourceByStartsWith("ACCT_QUEST").ToList();
            switch (SelectedVersion.Key) {
                case "1":
                    txtQ1Text = _qNameList.Where(m => m.Key == "QUEST_V1_Q1").Single().wDescr + "\n" + _qNameList.Where(m => m.Key == "QUEST_V1_Q1E").Single().wDescr;
                    txtQ2Text = _qNameList.Where(m => m.Key == "QUEST_V1_Q2").Single().wDescr + "\n" + _qNameList.Where(m => m.Key == "QUEST_V1_Q2E").Single().wDescr;
                    txtQ3Text = _qNameList.Where(m => m.Key == "QUEST_V1_Q3").Single().wDescr + "\n" + _qNameList.Where(m => m.Key == "QUEST_V1_Q3E").Single().wDescr;
                    txtQ4Text = _qNameList.Where(m => m.Key == "QUEST_V1_Q4").Single().wDescr + "\n" + _qNameList.Where(m => m.Key == "QUEST_V1_Q4E").Single().wDescr;
                    txtQ5Text = _qNameList.Where(m => m.Key == "QUEST_V1_Q5").Single().wDescr + "\n" + _qNameList.Where(m => m.Key == "QUEST_V1_Q5E").Single().wDescr;
                    QueQ1AnsList = new SelectionList<Option>(Func.Get_ValueSource("ACCT_RECOMTYPE"));
                    QueQ2AnsList = new SelectionList<Option>(Func.Get_ValueSource("ACCT_SATIS"));
                    QueQ3AnsList = new SelectionList<Option>(Func.Get_ValueSource("ACCT_SATIS"));
                    QueQ4AnsList = new SelectionList<Option>(Func.Get_ValueSource("ACCT_EXP"));
                    QueQ5AnsList = new SelectionList<Option>(Func.Get_ValueSource("ACCT_SATIS"));
                    IsShowQList = true;
                    break;
                case "2":
                    txtQ1Text = _qNameList.Where(m => m.Key == "QUEST_V2_Q1").Single().wDescr + "\n" + _qNameList.Where(m => m.Key == "QUEST_V2_Q1E").Single().wDescr;
                    txtQ2Text = _qNameList.Where(m => m.Key == "QUEST_V2_Q2").Single().wDescr + "\n" + _qNameList.Where(m => m.Key == "QUEST_V2_Q2E").Single().wDescr;
                    txtQ3Text = _qNameList.Where(m => m.Key == "QUEST_V2_Q3").Single().wDescr + "\n" + _qNameList.Where(m => m.Key == "QUEST_V2_Q3E").Single().wDescr;
                    txtQ4Text = _qNameList.Where(m => m.Key == "QUEST_V2_Q4").Single().wDescr + "\n" + _qNameList.Where(m => m.Key == "QUEST_V2_Q4E").Single().wDescr;
                    txtQ5Text = _qNameList.Where(m => m.Key == "QUEST_V2_Q5").Single().wDescr + "\n" + _qNameList.Where(m => m.Key == "QUEST_V2_Q5E").Single().wDescr;
                    QueQ1AnsList = new SelectionList<Option>(Func.Get_ValueSource("ACCT_RECOMTYPE"));
                    QueQ2AnsList = new SelectionList<Option>(Func.Get_ValueSource("ACCT_SERVICE"));
                    QueQ3AnsList = new SelectionList<Option>(Func.Get_ValueSource("ACCT_SATIS2"));
                    QueQ4AnsList = new SelectionList<Option>(Func.Get_ValueSource("ACCT_IMPRESSION"));
                    QueQ5AnsList = new SelectionList<Option>(Func.Get_ValueSource("ACCT_COMMENT"));
                    IsShowQList = true;
                    break;
                default:
                    IsShowQList = false;
                    break;
            }
        }

        #endregion
    }
}

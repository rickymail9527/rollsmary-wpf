using GalaSoft.MvvmLight;

namespace RollsMary.Report.Helpers {
    public abstract class InsertBase : ViewModelBase {
        public string wParamName { get; set; }
        public string wDesc { get; set; }
        public string wTextBlock { get; set; }
        public bool wIsDisable { get; set; }
    }
}

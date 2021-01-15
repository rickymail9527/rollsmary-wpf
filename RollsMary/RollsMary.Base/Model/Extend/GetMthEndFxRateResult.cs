using RollsMary.Base.Model;
using System;

namespace RollsMary.Base.BaseService {
    public partial class GetMthEndFxRateResult {
        private bool __wIsEnableEdit = true;

        public bool wIsEnableEdit
        {
            get { return __wIsEnableEdit; }
            set
            {
                __wIsEnableEdit = value;
                this.RaisePropertyChanged("wIsEnableEdit");
            }
        }
    }
}

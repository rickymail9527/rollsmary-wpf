namespace RollsMary.Base.BaseService {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public partial class SUNCRM_GetAgentType_tagsResult {


        public bool VisRemark {
            get {
                if (!string.IsNullOrEmpty(wRemark)) {
                    return true;
                }
                return false;
            }
        }



    }
}
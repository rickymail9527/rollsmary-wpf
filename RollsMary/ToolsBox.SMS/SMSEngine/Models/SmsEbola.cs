using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace SMSEngine.Models {

    public class SMSEbola {

        //public dynamic GlobalVar = new ExpandoObject();
        public GlobalVar GlobalVar = new GlobalVar();

        public SMSEbola() {
            Data.Add("globalvar", GlobalVar);
        }

        public string Lang { get; set; }

        public RecipientType RecipientType { get; set; }

        public TemplateType TemplateType { get; set; }

        private Dictionary<string, object> __Data = new Dictionary<string, object>();

        public Dictionary<string, object> Data {
            get {
                return __Data;
            }
        }

        //private Dictionary<string, dynamic> __Context = new Dictionary<string, dynamic>(StringComparer.InvariantCultureIgnoreCase);
        //public Dictionary<string, dynamic> Context
        //{
        //    get
        //    {
        //        return __Context;
        //    }
        //    set
        //    {
        //        __Context = value;
        //    }
        //}
        public List<L2Object> L2ObjectList { get; set; }

        private List<DebugStage> __DebugStageList = new List<DebugStage>();

        /// <summary>
        /// Use DebugStageListAdd() to add DebugStage
        /// </summary>
        public ReadOnlyCollection<DebugStage> DebugStageList {
            get {
                return __DebugStageList.AsReadOnly();
            }
        }

        public void DebugStageListAdd(DebugStage pds) {
            __DebugStageList.Add(pds);
        }

        public SMSStage1Model l1 { get; set; }

        public IEnumerable<SMSStage2Model> l2List { get; set; }

        public bool IsW2TagPresent {
            get {
                if (L2ObjectList == null)
                    return false;
                return L2ObjectList.Any(r => r.L2ObjectType == TType.w2PlaceHolderType);
            }
        }

        public bool IsDataTagPresent {
            get {
                if (L2ObjectList == null)
                    return false;
                return L2ObjectList.Any(r => r.L2ObjectType == TType.wDataType);
            }
        }

        public bool IsL2FinishedPresent {
            get {
                if (L2ObjectList == null)
                    return false;
                return L2ObjectList.Any(r => r.L2ObjectType == TType.wL2Finished || r.L2ObjectType == TType.wL2CalcFinished);
            }
        }

        private string __L4SmsResult;

        public string L4SmsResult {
            get {
                return __L4SmsResult;
            }
        }

        public void SetL4SmsResult(string result) {
            __L4SmsResult = result;
        }
    }
}
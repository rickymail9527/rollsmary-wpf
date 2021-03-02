using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Queue.Helper {
    public static class QueueInfo {

        private static Dictionary<long, string> __ApiLogDoneList = new Dictionary<long, string>();
        /// <summary>
        /// 已經Done的加入這個位置，避免重覆處理
        /// </summary>
        public static Dictionary<long, string> ApiLogDoneList
        {
            get { return __ApiLogDoneList; }
            set { __ApiLogDoneList = value; }
        }

        public static bool AddApiLogDone(long pRowID, string pResponse) {
            if (__ApiLogDoneList.ContainsKey(pRowID)) {
                //string _msg =  string.Format("ApiLog重覆Call, pRowID={0}, {1}", pRowID, pResponse);
                // LogUtil.Log(LogType.Fatal, _msg);
                return false;
            }
            __ApiLogDoneList.Add(pRowID, pResponse);
            return true;
        }


        private static List<long> __QueProcsDoneList = new List<long>();

        public static List<long> QueProcsDoneList
        {
            get { return __QueProcsDoneList; }
            set { __QueProcsDoneList = value; }
        }

        public static bool AddQueProcsDone(long pRowID) {
            if (__QueProcsDoneList.Contains(pRowID)) {
                return false;
            }
            __QueProcsDoneList.Add(pRowID);
            return true;

        }



    }
}

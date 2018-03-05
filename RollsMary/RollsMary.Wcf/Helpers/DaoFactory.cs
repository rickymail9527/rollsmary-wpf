using RollsMary.Share.Global.Constants;
using System;

namespace RollsMary.Wcf {

    public sealed class DaoFactory {
        private static volatile DaoFactory instance;
        private static object syncRoot = new Object();

        private DaoFactory() {
        }

        public static DaoFactory Instance {
            get {
                if (instance == null) {
                    lock (syncRoot) {
                        if (instance == null)
                            instance = new DaoFactory();
                    }
                }
                return instance;
            }
        }

        public string ReturnSuccessMsg(int pReturnValue, string pMsg) {
            return ReturnSuccessMsg((long)pReturnValue, pMsg);
        }

        public string ReturnSuccessMsg(long pReturnValue, string pMsg) {
            string _msg = pMsg;
            if (pReturnValue == -1 || string.IsNullOrEmpty(_msg))
                if (string.IsNullOrEmpty(_msg))
                    _msg = ResultMsg.err_SYSTEM_ERROR.ToString();
            return _msg;
        }
    }
}
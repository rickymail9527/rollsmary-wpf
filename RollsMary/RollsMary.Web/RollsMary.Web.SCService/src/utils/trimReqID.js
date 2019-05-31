export default function trimReqID(reqID) {
  // this is a helper function to get only the last 8 digits of the requestID
  return reqID.slice(-8);
}

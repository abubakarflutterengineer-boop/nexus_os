class GanttSlice {
  final String processId;
  final int start;
  final int end;

  const GanttSlice(this.processId, this.start, this.end);

  int get duration => end - start;
}
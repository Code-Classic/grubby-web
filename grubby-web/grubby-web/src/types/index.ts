// ── Request / Response types matching Spring Boot DTOs exactly ──────────────

export interface GenerateBrdRequest {
  repoUrl: string;
  branch?: string;
  commitSha?: string;
  featureContext?: string;
  /** Optional: user-supplied context summary — AI skips its own pass and uses this verbatim. */
  contextSummary?: string;
  /** Optional: user-supplied gap analysis — AI skips its own pass and uses this verbatim. */
  gapAnalysis?: string;
  /** Optional: user-supplied requirements — AI skips its own pass and uses this verbatim. */
  requirementsInput?: string;
  /** Optional: user-supplied risks/assumptions — AI skips its own pass and uses this verbatim. */
  risksInput?: string;
  projectType?: string;
  authType?: 'none' | 'token';
  authToken?: string;
  forceReanalyze?: boolean;
  aiModel?: string;
  slackWebhookUrl?: string;
  options?: Record<string, string>;
}

export interface GenerateBrdResponse {
  requestId: string;
  status: string;
  message: string;
}

export type BrdStatusStage =
  | 'QUEUED'
  | 'CLONING_REPO'
  | 'ANALYZING_CODE'
  | 'GENERATING_AI_TEXT'
  | 'FORMATTING_DOCUMENT'
  | 'STORING_OUTPUT'
  | 'COMPLETED'
  | 'FAILED';

export interface BrdStatusResponse {
  requestId: string;
  status: BrdStatusStage;
  progressPct: number;
  stage: BrdStatusStage;
  errorMessage?: string;
}

export interface BrdPreviewResponse {
  requestId: string;
  format: string;
  content: string;
}

export interface ErrorResponse {
  timestamp: string;
  status: number;
  error: string;
  message: string;
  path: string;
}

export type DownloadFormat = 'pdf' | 'docx' | 'md';

// ── UI-level types ───────────────────────────────────────────────────────────

export interface BrdHistoryItem {
  id: string;
  repoUrl: string;
  branch?: string;
  featureContext?: string;
  status: BrdStatusStage;
  progressPct: number;
  stage: BrdStatusStage;
  errorMessage?: string;
  createdAt: string;
}

// ── Dashboard stats ──────────────────────────────────────────────────────────

export interface DashboardStats {
  total: number;
  completed: number;
  inProgress: number;
  failed: number;
}

// ── List endpoint types ──────────────────────────────────────────────────────

export interface BrdListItem {
  id: string;
  repoUrl: string;
  branch?: string;
  featureContext?: string;
  status: BrdStatusStage;
  stage: BrdStatusStage;
  progressPct: number;
  errorMessage?: string;
  createdAt: string;
}

export interface BrdPageResponse {
  content: BrdListItem[];
  page: number;
  size: number;
  totalElements: number;
  totalPages: number;
  last: boolean;
}

// ── Analysis types ───────────────────────────────────────────────────────────

export interface EndpointInfo {
  httpMethod: string;
  path: string;
  controller: string;
  method: string;
  summary?: string;
}

export interface RelevantFile {
  path: string;
  score: number;
  firstLines?: string;
}

export interface BrdAnalysisResponse {
  requestId: string;
  endpoints: EndpointInfo[];
  relevantFiles: RelevantFile[];
  notes: string[];
}

// ── Push types ───────────────────────────────────────────────────────────────

export interface PushRequest {
  // JIRA
  jiraUrl?: string;
  jiraApiToken?: string;
  jiraEmail?: string;
  jiraProjectKey?: string;
  epicKey?: string;
  // Linear
  linearApiKey?: string;
  linearTeamId?: string;
  linearProjectId?: string;
}

export interface PushResponse {
  success: boolean;
  issueId: string;
  issueUrl: string;
  message: string;
}

// ── Versioning types ─────────────────────────────────────────────────────────

export type BrdChangeType = 'GENERATED' | 'MANUAL_EDIT' | 'AI_REFINED';

export interface BrdVersionSummary {
  id: number;
  versionNumber: number;
  changeType: BrdChangeType;
  changePrompt: string | null;
  createdBy: string;
  createdAt: string;
}

export interface BrdVersionContent extends BrdVersionSummary {
  content: string;
}

// ── Timeline types ───────────────────────────────────────────────────────────

export type TimelineStatusStage =
  | 'QUEUED'
  | 'CLONING_REPO'
  | 'EXTRACTING_COMMITS'
  | 'GENERATING_DOCUMENT'
  | 'COMPLETED'
  | 'FAILED';

export interface TimelineStatusResponse {
  id: string;
  status: TimelineStatusStage;
  progressPct: number;
  stage: TimelineStatusStage;
  totalCommits: number | null;
  analyzedCommits: number | null;
  errorMessage?: string;
}

export interface TimelineListItem {
  id: string;
  repoUrl: string;
  branch: string;
  status: TimelineStatusStage;
  progressPct: number;
  totalCommits: number;
  analyzedCommits: number;
  createdAt: string;
}

// ── Timeline visual / analytics types ───────────────────────────────────────

export interface DiffSummary {
  changeType: 'ADD' | 'MODIFY' | 'DELETE' | 'RENAME' | 'COPY';
  path: string;
}

export interface CommitSnapshot {
  shortHash: string;
  author: string;
  date: string;        // ISO yyyy-MM-dd
  subject: string;
  fileCount: number;
  isMerge: boolean;
  isTagged: boolean;
  isFirst: boolean;
  score: number;
  changedFiles: DiffSummary[];
}

export interface AuthorStats {
  author: string;
  commitCount: number;
  totalFiles: number;
  firstCommit: string;
  lastCommit: string;
  primaryAreas: string[];
}

export interface ContributionSummary {
  authors: AuthorStats[];
  totalAuthors: number;
  mostActiveAuthor: string;
  knowledgeSilos: string[];
}

export interface ArchitectureSignal {
  date: string;
  type: string;
  title: string;
  description: string;
}

export interface ShareTimelineResponse {
  shareToken: string;
  shareUrl: string;
}

export interface TimelinePublicData {
  id: string;
  repoUrl: string;
  branch: string;
  totalCommits: number;
  analyzedCommits: number;
  markdownContent: string;
  commitDataJson: string;
  contributionJson: string;
  architectureJson: string;
  createdAt: string;
}

// ── Feature Progress types ───────────────────────────────────────────────────

export type FeatureStage = 'FOUNDATION' | 'CORE_LOGIC' | 'STABILIZATION' | 'ENHANCEMENT';

export interface FeatureStageBlock {
  stage: FeatureStage;
  label: string;
  startDate: string;
  endDate: string;
  commitCount: number;
  commitHashes: string[];
}

export interface FeatureCluster {
  name: string;
  displayName: string;
  firstSeen: string;
  lastModified: string;
  commitCount: number;
  stageBlocks: FeatureStageBlock[];
}

export interface FeatureProgressResult {
  features: FeatureCluster[];
  totalFeatures: number;
  analysisNote: string;
}

// ── Changelog types ──────────────────────────────────────────────────────────

export type ChangelogStatusStage =
  | 'QUEUED'
  | 'CLONING_REPO'
  | 'EXTRACTING_COMMITS'
  | 'GENERATING_DOCUMENT'
  | 'COMPLETED'
  | 'FAILED';

export interface ChangelogStatusResponse {
  id: string;
  status: ChangelogStatusStage;
  progressPct: number;
  stage: ChangelogStatusStage;
  commitCount: number | null;
  errorMessage?: string;
}

export interface ChangelogListItem {
  id: string;
  repoUrl: string;
  fromRef: string;
  toRef: string;
  status: ChangelogStatusStage;
  progressPct: number;
  commitCount: number;
  createdAt: string;
}

// ── BRD Context Documents ────────────────────────────────────────────────────

export interface BrdContextDocument {
  id: number;
  originalName: string;
  mimeType: string | null;
  sizeBytes: number;
  processingStatus: 'PENDING' | 'PROCESSED' | 'FAILED';
  uploadedAt: string;
}

// ── Confluence push ──────────────────────────────────────────────────────────

export interface ConfluencePushRequest {
  confluenceUrl: string;
  email: string;
  apiToken: string;
  spaceKey: string;
  parentPageId?: string;
  pageTitle?: string;
}

// ── Push history (stored locally per BRD) ───────────────────────────────────

export interface PushHistoryEntry {
  platform: 'jira' | 'linear' | 'confluence';
  issueId: string;
  issueUrl: string;
  pushedAt: string;
}

export type LibraryVisibility = "private" | "shared";
export type LibraryRole = "owner" | "admin" | "moderator" | "member" | "guest";
export type MediaKind = "movie" | "series" | "episode" | "video" | "documentary";
export type SourceKind = "provider" | "addon" | "upload" | "external" | "licensed";

export interface MediaItem {
  id: string;
  title: string;
  kind: MediaKind;
  synopsis?: string | null;
  poster_url?: string | null;
  backdrop_url?: string | null;
  release_year?: number | null;
}

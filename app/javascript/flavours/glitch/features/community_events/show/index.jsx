import { useIntl, defineMessages } from "react-intl";
import { Link } from "react-router-dom";
import { Helmet } from "@unhead/react/helmet";
import { Column } from "flavours/glitch/components/column";
import { EntryDetail } from "flavours/glitch/components/community_directory/entry_detail";
import config from "../config.json";

const messages = defineMessages({
  title: { id: "community.events.title", defaultMessage: "Community Events" },
  partOf: { id: "community.events.part_of", defaultMessage: "Part of" },
  programme: { id: "community.events.programme", defaultMessage: "Programme" },
});

// "Sat 19 Dec 2026 · 15:00" for a sub-event or main-event link.
const whenLabel = (evt, locale) => {
  const day = evt.event_date
    ? new Date(evt.event_date.slice(0, 10) + "T00:00:00").toLocaleDateString(locale, {
        weekday: "short",
        day: "numeric",
        month: "short",
        year: "numeric",
      })
    : "";
  return [day, evt.event_time].filter(Boolean).join(" · ");
};

const EventLink = ({ evt, locale }) => (
  <div className="community-entry-detail__field">
    <span className="community-entry-detail__field-label">{whenLabel(evt, locale)}</span>
    <Link to={`/community_events/${evt.id}`} className="community-entry-detail__link">
      {evt.event_name}
    </Link>
  </div>
);

// Links between a festival's main event and its sub-events. Reuses the
// detail page's own group/field classes, so it needs no new CSS.
const EventProgramme = ({ entry, locale }) => {
  const intl = useIntl();
  const parent = entry.get("parent_event");
  const subs = entry.get("sub_events");
  const parentEvt = parent && typeof parent.toJS === "function" ? parent.toJS() : parent;
  const subList = subs && typeof subs.toJS === "function" ? subs.toJS() : subs || [];

  if (!parentEvt && subList.length === 0) return null;

  return (
    <>
      {parentEvt && (
        <div className="community-entry-detail__group">
          <h3 className="community-entry-detail__group-title">
            {intl.formatMessage(messages.partOf)}
          </h3>
          <div className="community-entry-detail__fields">
            <EventLink evt={parentEvt} locale={locale} />
          </div>
        </div>
      )}
      {subList.length > 0 && (
        <div className="community-entry-detail__group">
          <h3 className="community-entry-detail__group-title">
            {intl.formatMessage(messages.programme)}
          </h3>
          <div className="community-entry-detail__fields">
            {subList.map((evt) => (
              <EventLink key={evt.id} evt={evt} locale={locale} />
            ))}
          </div>
        </div>
      )}
    </>
  );
};

const renderProgramme = (entry, locale) => <EventProgramme entry={entry} locale={locale} />;

// No ColumnHeader here — the colored category banner rendered by
// EntryDetail (entry_detail.jsx) takes over that role on detail pages,
// carried over from the list page's own ColumnHeader.
const CommunityEventsShow = ({ params, multiColumn }) => {
  const intl = useIntl();
  const t = intl.formatMessage(messages.title);
  return (
    <Column bindToDocument={!multiColumn} label={t}>
      <EntryDetail
        config={config}
        entryId={params?.id}
        multiColumn={multiColumn}
        renderExtra={renderProgramme}
      />
      <Helmet>
        <title>{t}</title>
        <meta name="robots" content="noindex" />
      </Helmet>
    </Column>
  );
};
export default CommunityEventsShow;

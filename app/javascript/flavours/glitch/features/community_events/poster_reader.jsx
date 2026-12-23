// "Read a poster" for the Add Event form (admins, moderators, trusted
// members). The photo is uploaded like any event photo, read by Claude on
// the server, and the result is shown for a person to check:
//  - one event: the normal form below is filled in;
//  - a programme (several events): one card per event, created together,
//    optionally under a main event, or merged into one multi-day event.
// Nothing is saved until the person submits.
import { useState, useEffect, useCallback, useRef } from "react";
import { useIntl, defineMessages } from "react-intl";
import { useHistory } from "react-router-dom";
import api from "flavours/glitch/api";
import { useIdentity } from "flavours/glitch/identity_context";
import { compressImage } from "flavours/glitch/utils/compress_image";
import { fieldLabel } from "flavours/glitch/components/community_directory/translation_helpers";
import config from "./config.json";

const messages = defineMessages({
  readPoster: { id: "community.events.poster.read", defaultMessage: "Read a poster" },
  help: {
    id: "community.events.poster.help",
    defaultMessage:
      "Take or choose a photo of an event poster. The form fills in for you to check before submitting.",
  },
  uploading: { id: "community.events.poster.uploading", defaultMessage: "Uploading the photo…" },
  reading: {
    id: "community.events.poster.reading",
    defaultMessage: "Reading the poster… this takes about 10 seconds.",
  },
  failed: {
    id: "community.events.poster.failed",
    defaultMessage:
      "The poster could not be read. Try a sharper, straighter photo, or fill in the form by hand.",
  },
  notPoster: {
    id: "community.events.poster.not_poster",
    defaultMessage:
      "This doesn't look like an event poster. Try another photo, or fill in the form by hand.",
  },
  filled: {
    id: "community.events.poster.filled",
    defaultMessage: "Filled in from the poster. Check every field before submitting.",
  },
  pleaseCheck: { id: "community.events.poster.please_check", defaultMessage: "Please check:" },
  programmeFound: {
    id: "community.events.poster.programme_found",
    defaultMessage: "This poster lists {count} events. Check each one, then create them together.",
  },
  createMain: {
    id: "community.events.poster.create_main",
    defaultMessage: "Also create a main event for the whole programme",
  },
  programmeTitle: {
    id: "community.events.poster.programme_title",
    defaultMessage: "Programme title",
  },
  include: { id: "community.events.poster.include", defaultMessage: "Include this event" },
  contact: { id: "community.events.poster.contact", defaultMessage: "Organizer / contact" },
  createCount: {
    id: "community.events.poster.create_count",
    defaultMessage: "Create {count} events",
  },
  creating: { id: "community.events.poster.creating", defaultMessage: "Creating events…" },
  asOne: {
    id: "community.events.poster.as_one",
    defaultMessage: "Make it one multi-day event instead",
  },
  startOver: { id: "community.events.poster.start_over", defaultMessage: "Cancel" },
  createFailed: {
    id: "community.events.poster.create_failed",
    defaultMessage: "Some events could not be created: {error}",
  },
});

const FIELD = Object.fromEntries(config.fields.map((f) => [f.db_name, f]));
const FALLBACK_CATEGORY = "Community Gathering";

// One event from the reader -> the form's field names.
const toFields = (evt, result) => ({
  event_name: evt.event_name,
  event_date: evt.event_date,
  event_time: evt.event_time || "",
  end_date: evt.end_date || "",
  location_town_city: evt.location_town_city,
  event_description: evt.event_description,
  category: evt.categories?.length ? evt.categories : [FALLBACK_CATEGORY],
  contact_info_1: result.contact || result.organizer || "",
  telephone: result.telephone || "",
  website: result.website || "",
});

// A programme merged into one multi-day event.
const mergeProgramme = (events, result, title) => {
  const dates = events.map((e) => e.event_date).sort();
  const ends = events.map((e) => e.end_date || e.event_date).sort();
  const lines = events.map((e) =>
    [e.event_date, e.event_time, e.event_name].filter(Boolean).join(" · "),
  );
  const cats = [...new Set(events.flatMap((e) => e.categories || []))].slice(0, 3);
  return {
    ...toFields(events[0], result),
    event_name: title || events[0].event_name,
    event_date: dates[0],
    event_time: "",
    end_date: ends[ends.length - 1] !== dates[0] ? ends[ends.length - 1] : "",
    event_description: lines.join("\n"),
    category: cats.length ? cats : [FALLBACK_CATEGORY],
  };
};

const TextInput = ({ id, label, value, onChange, type = "text", required, multiline }) => (
  <div className="community-entry-form__field community-entry-form__field--full">
    <label htmlFor={id} className="community-entry-form__label">
      {label}
      {required && <span className="community-entry-form__required"> *</span>}
    </label>
    {multiline ? (
      <textarea
        id={id}
        className="community-entry-form__input"
        rows={3}
        value={value || ""}
        onChange={(e) => onChange(e.target.value)}
      />
    ) : (
      <input
        id={id}
        type={type}
        className="community-entry-form__input"
        value={value || ""}
        required={required}
        onChange={(e) => onChange(e.target.value)}
      />
    )}
  </div>
);

const ProgrammeReview = ({ result, media, onUseAsOne, onCancel }) => {
  const intl = useIntl();
  const history = useHistory();
  const locale = intl.locale;
  const [items, setItems] = useState(() =>
    result.events.map((e) => ({ ...toFields(e, result), include: true })),
  );
  const [withMain, setWithMain] = useState(true);
  const [title, setTitle] = useState(result.programme_title || "");
  const [contact, setContact] = useState(result.contact || result.organizer || "");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState(null);

  const included = items.filter((i) => i.include);
  const total = included.length + (withMain ? 1 : 0);

  const update = (idx, key, val) =>
    setItems((prev) => prev.map((it, i) => (i === idx ? { ...it, [key]: val } : it)));

  const post = (entry) =>
    api()
      .post(config.api_endpoint, { entry, media_ids: [media.mediaId] })
      .then((res) => res.data);

  const create = useCallback(async () => {
    setBusy(true);
    setError(null);
    try {
      let mainId = null;
      if (withMain) {
        const main = mergeProgramme(included, result, title);
        const created = await post({ ...main, contact_info_1: contact });
        mainId = created.id;
      }
      let firstId = mainId;
      for (const item of included) {
        const { include, ...fields } = item; // eslint-disable-line no-unused-vars
        const created = await post({
          ...fields,
          contact_info_1: contact,
          ...(mainId ? { parent_event_id: mainId } : {}),
        });
        firstId = firstId || created.id;
      }
      history.push(`/community_events/${firstId}`);
    } catch (err) {
      const msg = err?.response?.data?.errors?.join(", ") || err?.message || "";
      setError(intl.formatMessage(messages.createFailed, { error: msg }));
      setBusy(false);
    }
  }, [included, withMain, title, contact, result, history, intl]); // eslint-disable-line react-hooks/exhaustive-deps

  return (
    <div>
      <p className="community-entry-form__group-title">
        {intl.formatMessage(messages.programmeFound, { count: result.events.length })}
      </p>

      <fieldset className="community-entry-form__group">
        <label className="community-entry-form__label">
          <input
            type="checkbox"
            checked={withMain}
            onChange={(e) => setWithMain(e.target.checked)}
          />{" "}
          {intl.formatMessage(messages.createMain)}
        </label>
        {withMain && (
          <TextInput
            id="poster-programme-title"
            label={intl.formatMessage(messages.programmeTitle)}
            value={title}
            onChange={setTitle}
            required
          />
        )}
        <TextInput
          id="poster-contact"
          label={intl.formatMessage(messages.contact)}
          value={contact}
          onChange={setContact}
          required
        />
      </fieldset>

      {items.map((item, idx) => (
        <fieldset key={idx} className="community-entry-form__group">
          <label className="community-entry-form__label">
            <input
              type="checkbox"
              checked={item.include}
              onChange={(e) => update(idx, "include", e.target.checked)}
            />{" "}
            {intl.formatMessage(messages.include)}
          </label>
          {item.include && (
            <div className="community-entry-form__row community-entry-form__row--cols-1">
              <TextInput
                id={`poster-${idx}-name`}
                label={fieldLabel(FIELD.event_name, locale)}
                value={item.event_name}
                onChange={(v) => update(idx, "event_name", v)}
                required
              />
              <TextInput
                id={`poster-${idx}-date`}
                type="date"
                label={fieldLabel(FIELD.event_date, locale)}
                value={item.event_date}
                onChange={(v) => update(idx, "event_date", v)}
                required
              />
              <TextInput
                id={`poster-${idx}-time`}
                type="time"
                label={fieldLabel(FIELD.event_time, locale)}
                value={item.event_time}
                onChange={(v) => update(idx, "event_time", v)}
              />
              <TextInput
                id={`poster-${idx}-place`}
                label={fieldLabel(FIELD.location_town_city, locale)}
                value={item.location_town_city}
                onChange={(v) => update(idx, "location_town_city", v)}
                required
              />
              <TextInput
                id={`poster-${idx}-desc`}
                label={fieldLabel(FIELD.event_description, locale)}
                value={item.event_description}
                onChange={(v) => update(idx, "event_description", v)}
                multiline
              />
            </div>
          )}
        </fieldset>
      ))}

      {error && <p className="community-entry-form__error">{error}</p>}

      <div className="community-entry-form__actions">
        <button
          type="button"
          className="button"
          disabled={busy || included.length === 0 || !contact.trim() || (withMain && !title.trim())}
          onClick={create}
        >
          {busy
            ? intl.formatMessage(messages.creating)
            : intl.formatMessage(messages.createCount, { count: total })}
        </button>{" "}
        <button
          type="button"
          className="button button-secondary"
          disabled={busy || included.length === 0}
          onClick={() => onUseAsOne(mergeProgramme(included, result, title))}
        >
          {intl.formatMessage(messages.asOne)}
        </button>{" "}
        <button
          type="button"
          className="button button-secondary"
          disabled={busy}
          onClick={onCancel}
        >
          {intl.formatMessage(messages.startOver)}
        </button>
      </div>
    </div>
  );
};

// onPrefill({ fields, images }) fills the Add Event form below.
// onProgrammeChange(bool) lets the page hide that form while a programme
// is being reviewed.
export const PosterReader = ({ onPrefill, onProgrammeChange }) => {
  const intl = useIntl();
  const { signedIn } = useIdentity();
  const [allowed, setAllowed] = useState(false);
  const [status, setStatus] = useState(null); // "uploading" | "reading" | null
  const [notice, setNotice] = useState(null); // { kind, text, hints }
  const [programme, setProgramme] = useState(null); // { result, media }
  const fileRef = useRef(null);

  useEffect(() => {
    if (!signedIn) return undefined;
    let cancelled = false;
    api()
      .get(`${config.api_endpoint}/poster_access`)
      .then((res) => {
        if (!cancelled) setAllowed(!!res.data.allowed);
      })
      .catch(() => {});
    return () => {
      cancelled = true;
    };
  }, [signedIn]);

  const showProgramme = useCallback(
    (value) => {
      setProgramme(value);
      onProgrammeChange?.(!!value);
    },
    [onProgrammeChange],
  );

  const handleFile = useCallback(
    async (e) => {
      const file = e.target.files?.[0];
      e.target.value = "";
      if (!file) return;
      setNotice(null);
      showProgramme(null);
      try {
        setStatus("uploading");
        // 1568 px: the largest the model reads without downscaling; the
        // form's usual 1280 px loses small poster print.
        const compressed = await compressImage(file, { maxPx: 1568, quality: 0.88 });
        const fd = new FormData();
        fd.append("file", compressed);
        const up = await api().post("/api/v2/media", fd, {
          headers: { "Content-Type": "multipart/form-data" },
        });
        const media = {
          mediaId: String(up.data.id),
          previewUrl: up.data.url || up.data.preview_url,
        };

        setStatus("reading");
        const res = await api().post(`${config.api_endpoint}/read_poster`, {
          media_id: media.mediaId,
        });
        const result = res.data;
        const hints = result.uncertain || [];

        if (!result.is_event_poster || !result.events?.length) {
          setNotice({ kind: "warn", text: intl.formatMessage(messages.notPoster), hints: [] });
        } else if (result.events.length === 1) {
          onPrefill({ fields: toFields(result.events[0], result), images: [media] });
          setNotice({ kind: "ok", text: intl.formatMessage(messages.filled), hints });
        } else {
          showProgramme({ result, media });
          setNotice(hints.length ? { kind: "ok", text: "", hints } : null);
        }
      } catch {
        setNotice({ kind: "warn", text: intl.formatMessage(messages.failed), hints: [] });
      } finally {
        setStatus(null);
      }
    },
    [intl, onPrefill, showProgramme],
  );

  if (!allowed) return null;

  return (
    <div>
      <fieldset className="community-entry-form__group">
        <button
          type="button"
          className="button"
          disabled={!!status}
          onClick={() => fileRef.current?.click()}
        >
          📷 {intl.formatMessage(messages.readPoster)}
        </button>
        <input
          ref={fileRef}
          type="file"
          accept="image/*"
          hidden
          onChange={handleFile}
          aria-label={intl.formatMessage(messages.readPoster)}
        />
        <p className="community-entry-form__label">
          {status === "uploading" && intl.formatMessage(messages.uploading)}
          {status === "reading" && intl.formatMessage(messages.reading)}
          {!status && intl.formatMessage(messages.help)}
        </p>

        {notice && (
          <div className="community-entry-form__duplicate-warning" role="status">
            {notice.text && (
              <p className="community-entry-form__duplicate-warning-text">{notice.text}</p>
            )}
            {notice.hints.length > 0 && (
              <>
                <p className="community-entry-form__duplicate-warning-text">
                  {intl.formatMessage(messages.pleaseCheck)}
                </p>
                <ul className="community-entry-form__duplicate-list">
                  {notice.hints.map((h, i) => (
                    <li key={i} className="community-entry-form__duplicate-item">
                      {h}
                    </li>
                  ))}
                </ul>
              </>
            )}
          </div>
        )}
      </fieldset>

      {programme && (
        <ProgrammeReview
          result={programme.result}
          media={programme.media}
          onUseAsOne={(fields) => {
            onPrefill({ fields, images: [programme.media] });
            showProgramme(null);
            setNotice({ kind: "ok", text: intl.formatMessage(messages.filled), hints: [] });
          }}
          onCancel={() => {
            showProgramme(null);
            setNotice(null);
          }}
        />
      )}
    </div>
  );
};

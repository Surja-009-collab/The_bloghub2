<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Resources - The Blog Hub</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        *, *::before, *::after { margin:0; padding:0; box-sizing:border-box;  }
        body { display:flex; min-height:100vh; background:#f8fafc; color:#1e293b;font-family:'Sora',sans-serif; }
        .main { flex:1; padding:36px 40px 60px; overflow-y:auto; }

        .page-header { display:flex; justify-content:space-between; align-items:flex-start; margin-bottom:28px; flex-wrap:wrap; gap:12px; }
        .page-header h1 { font-size:clamp(22px,2.5vw,30px); font-weight:700; color:#0f172a; }
        .page-header p  { color:#64748b; margin-top:4px; font-size:14px; }
        .upload-btn {
            display:inline-flex; align-items:center; gap:7px;
            background:#3b82f6; color:white; padding:11px 22px;
            border-radius:11px; text-decoration:none; font-weight:600; font-size:14px;
            transition:0.2s; white-space:nowrap;
        }
        .upload-btn:hover { background:#2563eb; transform:translateY(-2px); }

        /* Banners */
        .banner { padding:10px 16px; border-radius:10px; margin-bottom:20px; font-size:13px; font-weight:600; }
        .banner-success { background:#dcfce7; color:#15803d; border:1px solid #bbf7d0; }
        .banner-error   { background:#fee2e2; color:#b91c1c; border:1px solid #fecaca; }

        /* Stats */
        .stats-row { display:grid; grid-template-columns:repeat(auto-fit,minmax(130px,1fr)); gap:16px; margin-bottom:26px; }
        .stat-box { background:white; padding:18px 20px; border-radius:14px; border:1px solid #e2e8f0; }
        .stat-box h4 { font-size:12px; color:#64748b; font-weight:600; text-transform:uppercase; }
        .stat-box p  { font-size:22px; font-weight:700; margin-top:6px; }

        /* Filter bar */
        .filter-bar { display:flex; gap:8px; margin-bottom:20px; flex-wrap:wrap; }
        .filter-btn { padding:7px 18px; border-radius:25px; border:1.5px solid #e2e8f0; background:white; cursor:pointer; font-size:12px; font-weight:600; color:#64748b; transition:0.2s; font-family:'Poppins',sans-serif; }
        .filter-btn.active { background:#3b82f6; color:white; border-color:#3b82f6; }

        /* Resource card — identical layout to blog card */
        .res-card {
            background:white; padding:20px 24px; border-radius:18px;
            border:1px solid #e2e8f0; margin-bottom:14px;
            display:flex; align-items:center; gap:16px;
            box-shadow:0 2px 8px rgba(0,0,0,0.03); transition:0.2s; flex-wrap:wrap;
        }
        .res-card:hover { border-color:#93c5fd; box-shadow:0 6px 20px rgba(0,0,0,0.05); }
        .res-card.hidden { display:none !important; }

        /* Thumbnail */
        .res-thumb {
            width:70px; height:56px; border-radius:10px; object-fit:cover;
            flex-shrink:0; border:1px solid #e2e8f0;
        }
        .res-thumb-ph {
            width:70px; height:56px; border-radius:10px; flex-shrink:0;
            display:flex; align-items:center; justify-content:center; font-size:22px;
            background:linear-gradient(135deg,#dbeafe,#ede9fe);
        }
        .res-info { flex:1; min-width:0; }
        .res-info h3 { font-size:15px; font-weight:700; margin-bottom:6px; display:flex; align-items:center; gap:8px; flex-wrap:wrap; }
        .res-info p  { font-size:13px; color:#64748b; margin-bottom:7px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; max-width:500px; }
        .res-meta { display:flex; align-items:center; gap:16px; font-size:12px; color:#94a3b8; flex-wrap:wrap; }

        /* Badges */
        .badge { padding:3px 10px; border-radius:8px; font-size:10px; font-weight:800; text-transform:uppercase; white-space:nowrap; }
        .badge-published { background:#dcfce7; color:#15803d; }
        .badge-pending   { background:#fef3c7; color:#b45309; }
        .badge-draft     { background:#f1f5f9; color:#64748b; }
        .badge-rejected  { background:#fee2e2; color:#b91c1c; }
        .badge-approved  { background:#dcfce7; color:#15803d; }
        .type-badge { padding:3px 9px; border-radius:7px; font-size:10px; font-weight:800; text-transform:uppercase; }
        .tbadge-pdf    { background:#fee2e2; color:#b91c1c; }
        .tbadge-doc    { background:#eff6ff; color:#1d4ed8; }
        .tbadge-link   { background:#dcfce7; color:#15803d; }
        .tbadge-ebook  { background:#fef3c7; color:#b45309; }
        .tbadge-course { background:#ede9fe; color:#7c3aed; }
        .tbadge-tool   { background:#f1f5f9; color:#475569; }

        /* Actions */
        .res-actions { display:flex; gap:8px; flex-shrink:0; }
        .action-btn {
            width:36px; height:36px; display:flex; align-items:center; justify-content:center;
            border-radius:10px; border:1.5px solid #e2e8f0; background:white;
            cursor:pointer; transition:0.2s; text-decoration:none; font-size:14px; font-family:'Poppins',sans-serif;
        }
        .action-btn:hover { border-color:#3b82f6; background:#eff6ff; }
        .action-btn.del:hover { border-color:#ef4444; background:#fef2f2; }
        .action-btn.view-btn {
            width:auto; padding:0 14px; font-size:12px; font-weight:600; color:#3b82f6;
        }

        /* Empty state */
        .empty-state { text-align:center; padding:60px; color:#94a3b8; }

        @media(max-width:700px) {
            .main { padding:24px 18px 50px; }
            .res-card { flex-direction:column; align-items:flex-start; }
        }
        
        /* ── View Modal ─────────────────────────────────────────── */
        .modal-overlay { display:none; position:fixed; inset:0; background:rgba(15,23,42,0.6); z-index:9000; align-items:center; justify-content:center; backdrop-filter:blur(4px); }
        .modal-overlay.open { display:flex; }
        .modal-box { background:white; border-radius:22px; padding:36px; width:94%; max-width:820px; max-height:88vh; overflow-y:auto; position:relative; }
        .modal-close { position:absolute; top:16px; right:18px; background:#f1f5f9; border:none; border-radius:8px; width:32px; height:32px; font-size:16px; cursor:pointer; color:#475569; }
        .modal-close:hover { background:#fee2e2; color:#b91c1c; }
        .modal-thumb { width:100%; max-height:280px; object-fit:cover; border-radius:14px; margin-bottom:20px; display:block; }
        .modal-title { font-size:20px; font-weight:700; margin-bottom:10px; color:#0f172a; font-family:'Poppins',sans-serif; }
        .modal-meta  { font-size:13px; color:#64748b; margin-bottom:14px; display:flex; gap:16px; flex-wrap:wrap; font-family:'Poppins',sans-serif; }
        .modal-desc  { font-size:14px; line-height:1.8; color:#374151; border-top:1px solid #f1f5f9; padding-top:16px; font-family:'Poppins',sans-serif; }
        .modal-btn { padding:10px 20px; border-radius:9px; border:none; cursor:pointer; font-size:13px; font-weight:600; transition:0.2s; font-family:'Poppins',sans-serif; display:inline-flex; align-items:center; gap:6px; text-decoration:none; }
        .modal-btn-view { background:#e0f2fe; color:#0369a1; }
        .modal-btn-view:hover { background:#0369a1; color:white; }
        .modal-btn-dl   { background:#dcfce7; color:#15803d; }
        .modal-btn-dl:hover { background:#16a34a; color:white; }

        /* ── File Viewer ─────────────────────────────────────────── */
        .viewer-overlay { display:none; position:fixed; inset:0; background:rgba(0,0,0,0.75); z-index:9999; align-items:center; justify-content:center; }
        .viewer-overlay.open { display:flex; }
        .viewer-box { background:#1e293b; border-radius:16px; padding:18px; width:95%; max-width:960px; height:88vh; display:flex; flex-direction:column; }
        .viewer-header { display:flex; justify-content:space-between; align-items:center; margin-bottom:12px; color:white; }
        .viewer-header h3 { font-size:15px; font-weight:600; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; max-width:80%; }
        .viewer-close { background:rgba(255,255,255,0.15); border:none; color:white; width:32px; height:32px; border-radius:8px; cursor:pointer; font-size:18px; flex-shrink:0; }
        .viewer-frame { flex:1; border:none; border-radius:10px; background:white; width:100%; }

        /* Category dropdown */
.cat-select {
    padding:8px 14px; border-radius:30px; border:1.5px solid #e2e8f0;
    background:white; font-size:13px; font-weight:600; color:#64748b;
    font-family:'Sora',sans-serif; cursor:pointer; outline:none; transition:0.2s;
    appearance:none; background-image:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' viewBox='0 0 24 24' fill='none' stroke='%2364748b' stroke-width='2.5'%3E%3Cpolyline points='6 9 12 15 18 9'/%3E%3C/svg%3E");
    background-repeat:no-repeat; background-position:right 12px center; padding-right:32px;
}
.cat-select:focus { border-color:#6366f1; color:#6366f1; }
    </style>
</head>
<body>
<jsp:include page="slidebar.jsp" />

<div class="main">

    <div class="page-header">
        <div>
            <h1>My Resources</h1>
            <p>Manage your shared PDFs, documents, and links.</p>
        </div>
        <a href="${pageContext.request.contextPath}/author/upload_resources" class="upload-btn">
            <i class="fa-solid fa-upload"></i> Upload Resource
        </a>
    </div>

    <!-- Banners -->
    <c:if test="${param.status eq 'success'}">
        <div class="banner banner-success">✅ Resource submitted for admin review!</div>
    </c:if>
    <c:if test="${param.status eq 'updated'}">
        <div class="banner banner-success">✅ Resource updated successfully!</div>
    </c:if>
    <c:if test="${not empty param.error}">
        <div class="banner banner-error">❌ Error: ${param.error}</div>
    </c:if>

    <!-- Stats -->
    <div class="stats-row">
        <div class="stat-box">
            <h4>Total</h4>
            <p>${resources.size()}</p>
        </div>
        <div class="stat-box">
            <h4>Approved</h4>
            <p style="color:#10b981;">
                <c:set var="ac" value="0"/>
                <c:forEach items="${resources}" var="r"><c:if test="${r.status eq 'approved'}"><c:set var="ac" value="${ac+1}"/></c:if></c:forEach>
                ${ac}
            </p>
        </div>
        <div class="stat-box">
            <h4>Pending</h4>
            <p style="color:#f59e0b;">
                <c:set var="pc" value="0"/>
                <c:forEach items="${resources}" var="r"><c:if test="${r.status eq 'pending'}"><c:set var="pc" value="${pc+1}"/></c:if></c:forEach>
                ${pc}
            </p>
        </div>
        <div class="stat-box">
            <h4>Drafts</h4>
            <p style="color:#6b7280;">
                <c:set var="dc" value="0"/>
                <c:forEach items="${resources}" var="r"><c:if test="${r.status eq 'draft'}"><c:set var="dc" value="${dc+1}"/></c:if></c:forEach>
                ${dc}
            </p>
        </div>
    </div>

    <!-- Filters -->
   <!-- my_resources.jsp — replace the filter-bar div -->
<div style="display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:8px;margin-bottom:20px;">
    <div class="filter-bar" style="margin-bottom:0;">
        <button class="filter-btn active" data-filter="all">All</button>
        <button class="filter-btn" data-filter="approved">✅ Approved</button>
        <button class="filter-btn" data-filter="pending">⏳ Pending</button>
        <button class="filter-btn" data-filter="draft">📝 Draft</button>
        <button class="filter-btn" data-filter="rejected">❌ Rejected</button>
    </div>
    <select class="cat-select" id="typeFilter" onchange="applyFilters()">
        <option value="">All Types</option>
        <option>PDF</option>
        <option>DOC</option>
        <option>Ebook</option>
        <option>Course</option>
        <option>Link</option>
        <option>Tool</option>
    </select>
</div>

    <!-- Resource list -->
    <c:choose>
        <c:when test="${empty resources}">
            <div class="empty-state">
                <div style="font-size:44px;margin-bottom:14px;">📂</div>
                <h3 style="font-size:16px;font-weight:600;color:#475569;">No resources yet</h3>
                <p style="margin-top:6px;font-size:14px;">Click "Upload Resource" to share your first resource.</p>
            </div>
        </c:when>
        <c:otherwise>
            <c:forEach items="${resources}" var="res">
            <div class="res-card" id="res-${res.id}"
                 data-status="${res.status}"
                 data-type="${res.type}"
                 data-title="${fn:escapeXml(res.title)}"
                 data-desc="${fn:escapeXml(res.description)}"
                 data-thumb="${not empty res.coverImage ? res.coverImage : ''}"
                 data-fileurl="${not empty res.filePath ? res.filePath : (not empty res.externalUrl ? res.externalUrl : '')}">

                <!-- Thumbnail -->
                <c:choose>
                    <c:when test="${not empty res.coverImage and res.coverImage ne ''}">
                        <img class="res-thumb"
                             src="${pageContext.request.contextPath}/${res.coverImage}"
                             alt="${res.title}"
                             onerror="this.outerHTML='<div class=\'res-thumb-ph\'>📄</div>'">
                    </c:when>
                    <c:otherwise>
                        <div class="res-thumb-ph">
                            <c:choose>
                                <c:when test="${res.type eq 'PDF'}">📄</c:when>
                                <c:when test="${res.type eq 'DOC'}">📝</c:when>
                                <c:when test="${res.type eq 'Link'}">🔗</c:when>
                                <c:when test="${res.type eq 'Ebook'}">📚</c:when>
                                <c:when test="${res.type eq 'Course'}">🎓</c:when>
                                <c:when test="${res.type eq 'Tool'}">🛠️</c:when>
                                <c:otherwise>📁</c:otherwise>
                            </c:choose>
                        </div>
                    </c:otherwise>
                </c:choose>

                <div class="res-info">
                    <h3>
                        ${res.title}
                        <span class="type-badge tbadge-${fn:toLowerCase(res.type)}">${res.type}</span>
                        <span class="badge badge-${res.status}">${res.status}</span>
                    </h3>
                    <p>${fn:substring(res.description, 0, 120)}<c:if test="${fn:length(res.description) > 120}">...</c:if></p>
                    <div class="res-meta">
                        <span>📅 <fmt:formatDate value="${res.createdAt}" pattern="MMM dd, yyyy"/></span>
                        <span>👁️ ${res.visibility}</span>
                        <c:if test="${res.downloads > 0}">
                            <span>⬇️ ${res.downloads} downloads</span>
                        </c:if>
                    </div>
                </div>

                <div class="res-actions">
                    <!-- View — opens modal like admin -->
                    <button class="action-btn view-btn" title="View"
                            onclick="viewResourceById(${res.id})">👁️ View</button>
                    <!-- Edit -->
                    <a href="${pageContext.request.contextPath}/author/edit-resource?id=${res.id}"
                       class="action-btn" title="Edit">✏️</a>
                    <!-- Delete -->
                    <button class="action-btn del" title="Delete"
                            data-id="${res.id}"
                            onclick="handleDelete(this.dataset.id)">🗑️</button>
                </div>
            </div>
            </c:forEach>
        </c:otherwise>
    </c:choose>
</div>

<!-- ── View Modal ──────────────────────────────────────────────── -->
<div id="viewModal" class="modal-overlay">
    <div class="modal-box">
        <button class="modal-close" onclick="closeViewModal()">✕</button>
        <img id="modalThumb" class="modal-thumb" src="" alt="" style="display:none;" onerror="this.style.display='none'">
        <div class="modal-title" id="modalTitle"></div>
        <div class="modal-meta"  id="modalMeta"></div>
        <div class="modal-desc"  id="modalDesc"></div>
        <div style="margin-top:20px;display:flex;gap:10px;flex-wrap:wrap;" id="modalActions"></div>
    </div>
</div>

<!-- ── File Viewer ─────────────────────────────────────────────── -->
<div id="viewerOverlay" class="viewer-overlay">
    <div class="viewer-box">
        <div class="viewer-header">
            <h3 id="viewerTitle">Resource</h3>
            <button class="viewer-close" onclick="closeViewer()">✕</button>
        </div>
        <iframe id="viewerFrame" class="viewer-frame" src="" allowfullscreen></iframe>
    </div>
</div>

<script>
    const CTX = '${pageContext.request.contextPath}';

    // ── Filter ───────────────────────────────────────────────────────
    let _activeFilter = 'all';
    document.querySelectorAll('.filter-btn').forEach(btn => {
        btn.addEventListener('click', () => {
            document.querySelectorAll('.filter-btn').forEach(b => b.classList.remove('active'));
            btn.classList.add('active');
            _activeFilter = btn.dataset.filter;
            applyFilters();
        });
    });
    function applyFilters() {
        const type = document.getElementById('typeFilter').value;
        document.querySelectorAll('.res-card').forEach(card => {
            const statusMatch = _activeFilter === 'all' || card.dataset.status === _activeFilter;
            const typeMatch   = !type || card.dataset.type === type;
            card.classList.toggle('hidden', !(statusMatch && typeMatch));
        });
    }

    // ── View Modal ───────────────────────────────────────────────────
    function viewResourceById(id) {
        const card = document.getElementById('res-' + id);
        if (!card) return;
        viewResource(
            id,
            card.dataset.title   || '',
            card.dataset.desc    || '',
            card.dataset.status  || '',
            card.dataset.type    || '',
            card.dataset.thumb   || '',
            card.dataset.fileurl || ''
        );
    }

    function viewResource(id, title, desc, status, type, thumb, fileUrl) {
        document.getElementById('modalTitle').textContent = title;
        document.getElementById('modalDesc').innerHTML    = desc || '(No description)';
        document.getElementById('modalMeta').innerHTML    =
            '<span>🗂️ ' + type + '</span>' +
            '<span><span class="badge badge-' + status + '">' + status + '</span></span>';

        const img = document.getElementById('modalThumb');
        if (thumb && thumb !== '') { img.src = CTX + '/' + thumb; img.style.display = 'block'; }
        else { img.style.display = 'none'; }

        const actDiv = document.getElementById('modalActions');
        if (fileUrl && fileUrl !== '') {
            const ext = fileUrl.split('.').pop().toLowerCase();
            if (['pdf','doc','docx'].includes(ext)) {
                actDiv.innerHTML =
                    '<button class="modal-btn modal-btn-view" onclick="openViewer(\'' + CTX + '/' + fileUrl + '\',\'' + title.replace(/'/g,"\\'") + '\')">' +
                        '<i class="fa-regular fa-eye"></i> View File</button>' +
                    '<button class="modal-btn modal-btn-dl" onclick="downloadFile(\'' + CTX + '/' + fileUrl + '\',\'' + title.replace(/'/g,"\\'") + '\')">' +
                        '⬇️ Download</button>';
            } else if (fileUrl.startsWith('http')) {
                actDiv.innerHTML =
                    '<a href="' + fileUrl + '" target="_blank" class="modal-btn modal-btn-view">↗ Open Link</a>';
            } else { actDiv.innerHTML = ''; }
        } else { actDiv.innerHTML = ''; }

        document.getElementById('viewModal').classList.add('open');
    }

    function closeViewModal() { document.getElementById('viewModal').classList.remove('open'); }
    document.getElementById('viewModal').addEventListener('click', function(e) {
        if (e.target === this) closeViewModal();
    });

    // ── File Viewer (iframe) ─────────────────────────────────────────
    function openViewer(url, title) {
        document.getElementById('viewerTitle').textContent = title;
        const ext   = url.split('.').pop().toLowerCase();
        const frame = document.getElementById('viewerFrame');
        frame.src   = (ext === 'pdf') ? url
                    : 'https://docs.google.com/gview?url=' + encodeURIComponent(window.location.origin + url.replace(CTX,'')) + '&embedded=true';
        document.getElementById('viewerOverlay').classList.add('open');
        closeViewModal();
    }
    function closeViewer() {
        document.getElementById('viewerFrame').src = '';
        document.getElementById('viewerOverlay').classList.remove('open');
    }
    document.getElementById('viewerOverlay').addEventListener('click', function(e) {
        if (e.target === this) closeViewer();
    });

    // ── Download ─────────────────────────────────────────────────────
    function downloadFile(url, filename) {
        const urlFilename = url.split('/').pop();
        const ext = urlFilename.split('.').pop().toLowerCase();
        const safeName = (filename && filename.trim())
            ? filename.trim().replace(/[^a-zA-Z0-9_\-\. ]/g, '_') + '.' + ext
            : urlFilename;
        fetch(url)
            .then(res => { if (!res.ok) throw new Error(); return res.blob(); })
            .then(blob => {
                const a = document.createElement('a');
                a.href = URL.createObjectURL(blob);
                a.download = safeName;
                document.body.appendChild(a);
                a.click();
                a.remove();
                URL.revokeObjectURL(a.href);
            })
            .catch(() => window.open(url, '_blank'));
    }

    // ── Delete ───────────────────────────────────────────────────────
    function handleDelete(id) {
        Swal.fire({
            title: 'Delete this resource?',
            text: 'This cannot be undone.',
            icon: 'warning', showCancelButton: true,
            confirmButtonColor: '#ef4444', confirmButtonText: 'Delete'
        }).then(r => {
            if (!r.isConfirmed) return;
            fetch(CTX + '/author/delete-resource', {
                method:'POST',
                headers:{'Content-Type':'application/x-www-form-urlencoded'},
                body:'id=' + id
            })
            .then(r => r.text())
            .then(data => {
                if (data === 'success') {
                    document.getElementById('res-' + id).remove();
                    Swal.fire({icon:'success', title:'Deleted!', timer:1500, showConfirmButton:false});
                } else {
                    Swal.fire('Error', 'Delete failed.', 'error');
                }
            });
        });
    }
</script>
</body>
</html>

import { Routes, Route, Navigate, useLocation } from 'react-router-dom'
import { RequireAuth, RedirectIfAuthed } from '@/components/shared/RouteGuard'
import AppLayout from '@/components/layout/AppLayout'
import LoginPage from '@/pages/LoginPage'
import DashboardPage from '@/pages/DashboardPage'
import FacultyProfilePage from '@/pages/faculty/FacultyProfilePage'
import StatusUpdatePage from '@/pages/faculty/StatusUpdatePage'
import QRCheckInPage from '@/pages/faculty/QRCheckInPage'
import AdminUsersPage from '@/pages/admin/AdminUsersPage'
import AdminActivityPage from '@/pages/admin/AdminActivityPage'
import AdminSettingsPage from '@/pages/admin/AdminSettingsPage'
import AdminLocationQRPage from '@/pages/admin/AdminLocationQRPage'
import ScheduleRequestPage from '@/pages/student/ScheduleRequestPage'
import FacultySchedulePage from '@/pages/faculty/FacultySchedulePage'
import ThesisSubmitPage from '@/pages/student/ThesisSubmitPage'
import ThesisReviewPage from '@/pages/faculty/ThesisReviewPage'
import FacultyAnnouncementsPage from '@/pages/faculty/FacultyAnnouncementsPage'
import StudentAnnouncementsPage from '@/pages/student/StudentAnnouncementsPage'
import ClassroomsPage from '@/pages/faculty/ClassroomsPage'
import MyClassesPage from '@/pages/student/MyClassesPage'
import ClassroomPage from '@/pages/ClassroomPage'

export default function AppRouter() {
  return (
    <Routes>
      <Route path="/" element={<Navigate to="/login" replace />} />

      <Route path="/login" element={
        <RedirectIfAuthed>
          <LoginPage />
        </RedirectIfAuthed>
      } />

      {/* All app pages as flat routes inside AppLayout */}
      <Route path="/app/dashboard" element={
        <RequireAuth>
          <AppLayout><DashboardPage /></AppLayout>
        </RequireAuth>
      } />

      <Route path="/app/faculty/profile" element={
        <RequireAuth roles={['faculty', 'admin']}>
          <AppLayout><FacultyProfilePage /></AppLayout>
        </RequireAuth>
      } />

      <Route path="/app/faculty/status" element={
        <RequireAuth roles={['faculty', 'admin']}>
          <AppLayout><StatusUpdatePage /></AppLayout>
        </RequireAuth>
      } />

      <Route path="/app/faculty/checkin" element={
        <RequireAuth roles={['faculty', 'admin']}>
          <AppLayout><QRCheckInPage /></AppLayout>
        </RequireAuth>
      } />

      <Route path="/app/admin/users" element={
        <RequireAuth roles={['admin']}>
          <AppLayout><AdminUsersPage /></AppLayout>
        </RequireAuth>
      } />

      <Route path="/app/admin/locations" element={
        <RequireAuth roles={['admin']}>
          <AppLayout><AdminLocationQRPage /></AppLayout>
        </RequireAuth>
      } />

      <Route path="/app/admin/activity" element={
        <RequireAuth roles={['admin']}>
          <AppLayout><AdminActivityPage /></AppLayout>
        </RequireAuth>
      } />

      <Route path="/app/admin/settings" element={
        <RequireAuth roles={['admin']}>
          <AppLayout><AdminSettingsPage /></AppLayout>
        </RequireAuth>
      } />

      <Route path="/app/student/schedule" element={
        <RequireAuth roles={['student']}>
          <AppLayout><ScheduleRequestPage /></AppLayout>
        </RequireAuth>
      } />

      <Route path="/app/faculty/schedule" element={
        <RequireAuth roles={['faculty', 'admin']}>
          <AppLayout><FacultySchedulePage /></AppLayout>
        </RequireAuth>
      } />

      <Route path="/app/student/submissions" element={
        <RequireAuth roles={['student']}>
          <AppLayout><ThesisSubmitPage /></AppLayout>
        </RequireAuth>
      } />

      <Route path="/app/faculty/submissions" element={
        <RequireAuth roles={['faculty', 'admin']}>
          <AppLayout><ThesisReviewPage /></AppLayout>
        </RequireAuth>
      } />

      {/* Faculty only: posting is restricted to faculty by RLS, so an admin
          here would see every write refused */}
      <Route path="/app/faculty/announcements" element={
        <RequireAuth roles={['faculty']}>
          <AppLayout><FacultyAnnouncementsPage /></AppLayout>
        </RequireAuth>
      } />

      <Route path="/app/student/announcements" element={
        <RequireAuth roles={['student']}>
          <AppLayout><StudentAnnouncementsPage /></AppLayout>
        </RequireAuth>
      } />

      {/* One classroom page for both roles, under each role's own path so the
          sidebar item stays highlighted inside a classroom */}
      <Route path="/app/faculty/classrooms" element={
        <RequireAuth roles={['faculty']}>
          <AppLayout><ClassroomsPage /></AppLayout>
        </RequireAuth>
      } />

      <Route path="/app/faculty/classrooms/:id" element={
        <RequireAuth roles={['faculty']}>
          <AppLayout><ClassroomPage /></AppLayout>
        </RequireAuth>
      } />

      <Route path="/app/student/classes" element={
        <RequireAuth roles={['student']}>
          <AppLayout><MyClassesPage /></AppLayout>
        </RequireAuth>
      } />

      <Route path="/app/student/classes/:id" element={
        <RequireAuth roles={['student']}>
          <AppLayout><ClassroomPage /></AppLayout>
        </RequireAuth>
      } />

      {/* Room codes printed before the faculty pages took their current
          address still open the check-in page, with the room id kept. */}
      <Route path="/app/:section/checkin" element={<CheckInRedirect />} />

      <Route path="*" element={<Navigate to="/login" replace />} />
    </Routes>
  )
}

function CheckInRedirect() {
  const { search } = useLocation()
  return <Navigate to={`/app/faculty/checkin${search}`} replace />
}
